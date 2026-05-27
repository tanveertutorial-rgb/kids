import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/accessibility_service.dart';
import '../services/purchase_service.dart';
import '../widgets/playful_3d_card.dart';
import '../widgets/playful_3d_button.dart';
import '../widgets/animated_count.dart';
import '../widgets/focus_chart.dart';
import 'premium_screen.dart';
import 'support_screen.dart';

class HomeScreen extends StatefulWidget {
  final PurchaseService purchaseService;
  const HomeScreen({super.key, required this.purchaseService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver, TickerProviderStateMixin {
  final AccessibilityServiceManager _serviceManager = AccessibilityServiceManager();
  bool _isServiceEnabled = false;
  bool _isBlockingEnabled = true;
  bool _isYoutubeShield = true;
  bool _isInstagramShield = true;
  bool _isFacebookShield = true;
  bool _isTikTokShield = true;
  bool _isSnapchatShield = true;
  bool _isLinkedinShield = true;
  bool _isDeepFocusActive = false;
  int _breakDuration = 5; // Minutes
  int _blockDelay = 0; // Seconds
  int _shortsBlockedCount = 0;
  bool _isBrowserProtectionEnabled = true; // Browser Bypass Protection
  int _streakCount = 3; // Protection Streak

  // Curious Mode (Breaks)
  int _curiousEndTime = 0;
  Timer? _curiousTimer;

  // Smart Schedules
  bool _isHomeworkShieldEnabled = false;
  bool _isBedtimeGuardEnabled = false;
  int _homeworkStartHour = 15; // 3:30 PM
  int _homeworkStartMin = 30;
  int _homeworkEndHour = 17; // 5:30 PM
  int _homeworkEndMin = 30;
  int _bedtimeStartHour = 21; // 9:00 PM
  int _bedtimeStartMin = 0;
  int _bedtimeEndHour = 7; // 7:00 AM
  int _bedtimeEndMin = 0;
  Timer? _scheduleTimer;

  BannerAd? _bannerAd;
  bool _isPremium = false;

  late AnimationController _pulseController;

  final List<String> _quotes = [
    '"Focus is the new IQ." — Cal Newport',
    '"Deep work is the superpower of the 21st century." — Cal Newport',
    '"Focus is a matter of deciding what things you are not going to do." — John Carmack',
    '"Your focus determines your reality." — George Lucas',
    '"Energy is localized. Small tasks leak the energy of big dreams." — James Clear',
    '"Discipline is choosing between what you want now and what you want most." — Abraham Lincoln',
    '"The successful warrior is the average man, with laser-like focus." — Bruce Lee',
  ];
  late String _currentQuote;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _loadStats();
    _checkServiceStatus();
    _initMonetization();
    _currentQuote = (_quotes..shuffle()).first;

    // Listen for real-time blocking events
    _serviceManager.onBlocked.listen((count) {
      if (mounted) {
        setState(() => _shortsBlockedCount = count);
      }
    });

    _startCuriousTimer();
    _startScheduleTimer();

  }

  void _startCuriousTimer() {
    _curiousTimer?.cancel();
    _curiousTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_curiousEndTime > DateTime.now().millisecondsSinceEpoch) {
        setState(() {});
      } else if (_curiousEndTime != 0) {
        setState(() => _curiousEndTime = 0);
        timer.cancel();
      }
    });
  }

  void _initMonetization() {
    _isPremium = widget.purchaseService.isPremium;
    widget.purchaseService.onStatusChanged = (status) {
      if (mounted) {
        setState(() {
          _isPremium = status;
          if (_isPremium) {
            _bannerAd?.dispose();
            _bannerAd = null;
          }
        });
      }
    };

    if (!_isPremium) {
      _loadBannerAd();
    }
  }

  void _loadBannerAd() {
    // Hidden as requested for production test banner ad removal.
  }

  void _startScheduleTimer() {
    _scheduleTimer?.cancel();
    _scheduleTimer = Timer.periodic(const Duration(minutes: 1), (_) => _checkSchedules());
    _checkSchedules();
  }

  void _checkSchedules() {
    if (!mounted) return;
    final now = DateTime.now();
    final nowMins = now.hour * 60 + now.minute;

    if (_isHomeworkShieldEnabled) {
      final start = _homeworkStartHour * 60 + _homeworkStartMin;
      final end = _homeworkEndHour * 60 + _homeworkEndMin;
      if (nowMins >= start && nowMins < end && !_isBlockingEnabled) {
        setState(() => _isBlockingEnabled = true);
      }
    }
    if (_isBedtimeGuardEnabled) {
      final start = _bedtimeStartHour * 60 + _bedtimeStartMin;
      final end = _bedtimeEndHour * 60 + _bedtimeEndMin;
      // bedtime crosses midnight
      final inWindow = nowMins >= start || nowMins < end;
      if (inWindow && !_isBlockingEnabled) {
        setState(() => _isBlockingEnabled = true);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    _bannerAd?.dispose();
    _curiousTimer?.cancel();
    _scheduleTimer?.cancel();
    super.dispose();
  }


  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkServiceStatus();
      _loadStats();
    }
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _shortsBlockedCount = prefs.getInt('shorts_blocked_count') ?? 0;
      _curiousEndTime = prefs.getInt('curious_mode_end_time') ?? 0;
      _isDeepFocusActive = prefs.getBool('is_deep_focus_active') ?? false;
      _isFacebookShield = prefs.getBool('is_facebook_shield_active') ?? true;
      _isTikTokShield = prefs.getBool('is_tiktok_shield_active') ?? true;
      _isSnapchatShield = prefs.getBool('is_snapchat_shield_active') ?? true;
      _isLinkedinShield = prefs.getBool('is_linkedin_shield_active') ?? true;
      _breakDuration = prefs.getInt('break_duration_minutes') ?? 5;
      _blockDelay = prefs.getInt('block_delay_seconds') ?? 0;
      _isBrowserProtectionEnabled = prefs.getBool('is_browser_protection_enabled') ?? true;
      _streakCount = prefs.getInt('protection_streak_count') ?? 3;
      // Smart Schedules
      _isHomeworkShieldEnabled = prefs.getBool('homework_shield_enabled') ?? false;
      _isBedtimeGuardEnabled = prefs.getBool('bedtime_guard_enabled') ?? false;
      _homeworkStartHour = prefs.getInt('hw_start_hour') ?? 15;
      _homeworkStartMin = prefs.getInt('hw_start_min') ?? 30;
      _homeworkEndHour = prefs.getInt('hw_end_hour') ?? 17;
      _homeworkEndMin = prefs.getInt('hw_end_min') ?? 30;
      _bedtimeStartHour = prefs.getInt('bed_start_hour') ?? 21;
      _bedtimeStartMin = prefs.getInt('bed_start_min') ?? 0;
      _bedtimeEndHour = prefs.getInt('bed_end_hour') ?? 7;
      _bedtimeEndMin = prefs.getInt('bed_end_min') ?? 0;
    });

  }

  Future<void> _checkServiceStatus() async {
    final isEnabled = await _serviceManager.isServiceEnabled();
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _isServiceEnabled = isEnabled;
      _isBlockingEnabled = prefs.getBool('is_blocking_enabled') ?? true;
      _isYoutubeShield = prefs.getBool('is_youtube_shield_active') ?? true;
      _isInstagramShield = prefs.getBool('is_instagram_shield_active') ?? true;
      _isFacebookShield = prefs.getBool('is_facebook_shield_active') ?? true;
      _isTikTokShield = prefs.getBool('is_tiktok_shield_active') ?? true;
      _isSnapchatShield = prefs.getBool('is_snapchat_shield_active') ?? true;
      _isLinkedinShield = prefs.getBool('is_linkedin_shield_active') ?? true;
      _isDeepFocusActive = prefs.getBool('is_deep_focus_active') ?? false;
      _breakDuration = prefs.getInt('break_duration_minutes') ?? 5;
      _blockDelay = prefs.getInt('block_delay_seconds') ?? 0;
    });

    if (isEnabled) {
      _serviceManager.startService();
    }
  }

  // Helper to validate actions (Settings Lock)
  Future<void> _validateAction(VoidCallback onConfirmed) async {
    if (!_isDeepFocusActive) {
      onConfirmed();
      return;
    }

    final bool solved = await _showChallengeDialog();
    if (solved) {
      onConfirmed();
    }
  }

  Future<bool> _showChallengeDialog() async {
    final int a = 10 + (DateTime.now().millisecond % 40);
    final int b = 5 + (DateTime.now().microsecondsSinceEpoch % 15);
    final int correctAnswer = a + b;
    final TextEditingController controller = TextEditingController();
    bool solved = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
          side: const BorderSide(color: Color(0xFF3C3C3C), width: 2),
        ),
        title: Text(
          'Parent Verification Lock 🔒',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w900, color: const Color(0xFF3C3C3C)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Solve this quick equation to unlock settings:',
              style: GoogleFonts.outfit(color: const Color(0xFF777777), fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20.h),
            Text(
              '$a + $b = ?',
              style: GoogleFonts.outfit(fontSize: 32.sp, fontWeight: FontWeight.w900, color: const Color(0xFF58CC02)),
            ),
            SizedBox(height: 20.h),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(color: Color(0xFF3C3C3C), fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'Answer here...',
                hintStyle: const TextStyle(color: Colors.black26),
                filled: true,
                fillColor: const Color(0xFFF0F0F0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Color(0xFF3C3C3C), width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Color(0xFF58CC02), width: 2),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF777777), fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            onPressed: () {
              if (int.tryParse(controller.text) == correctAnswer) {
                solved = true;
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Incorrect answer! Keep focused.')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF58CC02),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
                side: const BorderSide(color: Color(0xFF3C8B01), width: 1.5),
              ),
            ),
            child: const Text('Unlock', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    return solved;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFFFAF9F6), // Beautiful Soft Cream
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            children: [
              _buildHeader(),
              SizedBox(height: 12.h),
              if (_curiousEndTime > DateTime.now().millisecondsSinceEpoch) _buildCuriousStatusPill(),
              SizedBox(height: 20.h),
              _buildMascotSpeechCard(),
              SizedBox(height: 20.h),
              _buildStatusCard(),

              SizedBox(height: 24.h),
              _buildDeepFocusCard(),
              SizedBox(height: 24.h),
              _buildShieldSettings(),
              SizedBox(height: 24.h),
              _buildBrowserProtectionCard(),
              SizedBox(height: 24.h),
              _buildStatsRow(),
              SizedBox(height: 24.h),
              _buildInterventionSettings(),
              SizedBox(height: 24.h),
              _buildSmartSchedules(),
              SizedBox(height: 24.h),
              _buildAnalyticsSection(),

              if (!_isPremium) ...[
                SizedBox(height: 24.h),
                _buildCuriousModePromo(),
              ],
              SizedBox(height: 24.h),
              if (!_isServiceEnabled) ...[
                _buildPermissionWizard(),
                SizedBox(height: 16.h),
              ],
              _buildSecurityNotice(),
              SizedBox(height: 24.h),
              _buildFocusTip(),
              SizedBox(height: 100.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Focus Pulse',
              style: GoogleFonts.outfit(
                fontSize: 30.sp,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF3C3C3C),
                letterSpacing: -0.5,
              ),
            ),
            Text(
              'Your child is protected!',
              style: GoogleFonts.outfit(
                fontSize: 14.sp,
                color: const Color(0xFF777777),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SupportScreen()),
              ),
              icon: const Icon(Icons.help_outline_rounded, color: Color(0xFF3C3C3C), size: 28),
            ),
            SizedBox(width: 8.w),
            if (!_isPremium)
              _buildPremiumPill()
            else
              const Icon(Icons.verified_rounded, color: Colors.amber, size: 32),
          ],
        ),
      ],
    );
  }

  Widget _buildCuriousStatusPill() {
    final remaining = _curiousEndTime - DateTime.now().millisecondsSinceEpoch;
    final minutes = (remaining / 60000).floor();
    final seconds = ((remaining % 60000) / 1000).floor();

    return Playful3DCard(
      borderRadius: 16,
      backgroundColor: const Color(0xFFE1F5FE), // Soft blue
      borderColor: const Color(0xFF0288D1),
      shadowColor: const Color(0xFF0288D1),
      borderWidth: 2,
      shadowDepth: 3,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, color: Color(0xFF0288D1), size: 18),
          SizedBox(width: 8.w),
          Text(
            'BREAK ACTIVE: ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: GoogleFonts.outfit(
              fontSize: 12.sp,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF0288D1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumPill() {
    return Playful3DButton(
      width: 84.w,
      height: 38.h,
      borderRadius: 20,
      backgroundColor: const Color(0xFFFFC000), // Yellow gold
      shadowColor: const Color(0xFFD49B00),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PremiumScreen(purchaseService: widget.purchaseService)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.star_rounded, color: Colors.white, size: 16),
          SizedBox(width: 4.w),
          Text(
            'PLUS',
            style: GoogleFonts.outfit(fontSize: 11.sp, fontWeight: FontWeight.w900, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildMascotSpeechCard() {
    // Dynamic text based on current states
    String speechText = 'Social limits active. Let\'s make today productive! 🌳';
    if (_isHomeworkShieldEnabled) {
      speechText = 'Study hard, little human! No distractions on my watch! 📚👓';
    } else if (_isBedtimeGuardEnabled) {
      speechText = 'Shh... Bedtime Guard is active. Rest up for a great tomorrow! 🌙💤';
    } else if (_isDeepFocusActive) {
      speechText = 'Absolute silence mode. Maximum focus is active! 🤫⚡';
    } else if (_shortsBlockedCount > 0) {
      speechText = 'Woohoo! We blocked $_shortsBlockedCount shorts today. Keep it up! 🛡️🦉';
    }

    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(16.r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 3D Mascot Image with a beautiful background ring
          Column(
            children: [
              Container(
                padding: EdgeInsets.all(4.r),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF7E3),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF58CC02), width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/owl_mascot_3d.png',
                    width: 50.r,
                    height: 50.r,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              // Tactile Streak Badge
              GestureDetector(
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  final newStreak = _streakCount + 1;
                  await prefs.setInt('protection_streak_count', newStreak);
                  setState(() => _streakCount = newStreak);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('🔥 Streak boosted to $_streakCount Days! Keep going!'),
                      backgroundColor: const Color(0xFFFF9800),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFFF9800), width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 14),
                      SizedBox(width: 4.w),
                      Text(
                        '$_streakCount Days',
                        style: GoogleFonts.outfit(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFE65100),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 14.w),
          // Beautiful speech bubble pointing to the left
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAF9F6),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: const Color(0xFF3C3C3C), width: 2),
                  ),
                  child: Text(
                    speechText,
                    style: GoogleFonts.outfit(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF3C3C3C),
                      height: 1.3,
                    ),
                  ),
                ),
                // Bubble Triangle pointer to the left
                Positioned(
                  left: -8,
                  top: 20,
                  child: CustomPaint(
                    size: const Size(8, 12),
                    painter: BubbleTriangleLeftPainter(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.98, end: 1.0).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
      ),
      child: Playful3DCard(
        borderRadius: 24,
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
        backgroundColor: _isServiceEnabled ? const Color(0xFFEBF7E3) : const Color(0xFFFFECEB),
        borderColor: _isServiceEnabled ? const Color(0xFF58CC02) : const Color(0xFFEA2B2B),
        shadowColor: const Color(0xFF3C3C3C),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // Pulse dot
                Container(
                  width: 14.r,
                  height: 14.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isServiceEnabled ? const Color(0xFF58CC02) : const Color(0xFFEA2B2B),
                    boxShadow: [
                      BoxShadow(
                        color: _isServiceEnabled
                            ? const Color(0xFF58CC02).withOpacity(0.4)
                            : const Color(0xFFEA2B2B).withOpacity(0.4),
                        blurRadius: 10,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                ),
                SizedBox(width: 16.w),
                Text(
                  _isServiceEnabled ? 'BLOCKER IS ON' : 'BLOCKER IS OFF',
                  style: GoogleFonts.outfit(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w900,
                    color: _isServiceEnabled ? const Color(0xFF3B8A02) : const Color(0xFFEA2B2B),
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            Switch.adaptive(
              value: _isBlockingEnabled,
              onChanged: (v) => _validateAction(() async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('is_blocking_enabled', v);
                setState(() => _isBlockingEnabled = v);
              }),
              activeColor: const Color(0xFF58CC02),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeepFocusCard() {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(18.r),
      child: Row(
        children: [
          Opacity(
            opacity: _isDeepFocusActive ? 1.0 : 0.4,
            child: Image.asset(
              'assets/images/lock_3d.png',
              width: 32.r,
              height: 32.r,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Parental Settings Lock',
                  style: GoogleFonts.outfit(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF3C3C3C),
                  ),
                ),
                Text(
                  'Locks these settings behind a quick math challenge so children cannot turn them off!',
                  style: GoogleFonts.outfit(
                    fontSize: 12.sp,
                    color: const Color(0xFF777777),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: _isDeepFocusActive,
            onChanged: (v) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('is_deep_focus_active', v);
              setState(() => _isDeepFocusActive = v);

              if (v) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Settings lock active. Solve math to turn off.')),
                );
              }
            },
            activeColor: const Color(0xFF58CC02),
          ),
        ],
      ),
    );
  }

  Widget _buildShieldSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Apps to Block',
          style: GoogleFonts.outfit(
            fontSize: 18.sp,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF3C3C3C),
          ),
        ),
        SizedBox(height: 16.h),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 10.w,
          mainAxisSpacing: 10.h,
          childAspectRatio: 0.68,
          children: [
            _buildPlayfulShieldCard('YouTube', _isYoutubeShield, 'is_youtube_shield_active'),
            _buildPlayfulShieldCard('Instagram', _isInstagramShield, 'is_instagram_shield_active'),
            _buildPlayfulShieldCard('TikTok', _isTikTokShield, 'is_tiktok_shield_active'),
            _buildPlayfulShieldCard('Facebook', _isFacebookShield, 'is_facebook_shield_active'),
            _buildPlayfulShieldCard('Snapchat', _isSnapchatShield, 'is_snapchat_shield_active'),
            _buildPlayfulShieldCard('LinkedIn', _isLinkedinShield, 'is_linkedin_shield_active'),
          ],
        ),
      ],
    );
  }

  Widget _buildBrandedIcon(String platform, bool isActive) {
    Color brandColor;
    Widget iconChild;

    switch (platform) {
      case 'YouTube':
        brandColor = const Color(0xFFFF0000);
        iconChild = const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32);
        break;
      case 'Instagram':
        brandColor = const Color(0xFFE1306C);
        iconChild = const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 28);
        break;
      case 'TikTok':
        brandColor = const Color(0xFF010101);
        iconChild = const Icon(Icons.music_note_rounded, color: Colors.white, size: 28);
        break;
      case 'Facebook':
        brandColor = const Color(0xFF1877F2);
        iconChild = Text(
          'f',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontSize: 30.sp,
            fontWeight: FontWeight.w900,
          ),
        );
        break;
      case 'Snapchat':
        brandColor = const Color(0xFFFFFC00);
        iconChild = const Icon(Icons.snapchat_rounded, color: Colors.black, size: 28);
        break;
      case 'LinkedIn':
        brandColor = const Color(0xFF0077B5);
        iconChild = Text(
          'in',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w900,
          ),
        );
        break;
      default:
        brandColor = const Color(0xFF3C3C3C);
        iconChild = const Icon(Icons.android_rounded, color: Colors.white, size: 28);
    }

    return Container(
      width: 54.r,
      height: 54.r,
      decoration: BoxDecoration(
        color: isActive ? brandColor : const Color(0xFFCCCCCC),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF3C3C3C),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive ? brandColor.withOpacity(0.3) : Colors.black12,
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: iconChild,
    );
  }

  Widget _buildPlayfulShieldCard(String label, bool value, String prefKey) {
    return GestureDetector(
      onTap: () => _validateAction(() async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(prefKey, !value);
        _checkServiceStatus();
      }),
      child: Playful3DCard(
        borderRadius: 18,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 14.h),
        margin: const EdgeInsets.only(bottom: 4),
        borderWidth: 2,
        shadowDepth: 4,
        backgroundColor: Colors.white,
        borderColor: value ? const Color(0xFF58CC02) : const Color(0xFFCCCCCC),
        shadowColor: value ? const Color(0xFF3C8B01) : const Color(0xFFE5E5E5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildBrandedIcon(label, value),
            SizedBox(height: 8.h),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 13.sp,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF3C3C3C),
              ),
            ),
            SizedBox(height: 6.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: value ? const Color(0xFFEBF7E3) : const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: value ? const Color(0xFF58CC02) : const Color(0xFFCCCCCC),
                  width: 1.5,
                ),
              ),
              child: Text(
                value ? 'ACTIVE' : 'OFF',
                style: GoogleFonts.outfit(
                  fontSize: 8.sp,
                  fontWeight: FontWeight.w900,
                  color: value ? const Color(0xFF3B8A02) : const Color(0xFF888888),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrowserProtectionCard() {
    const List<Map<String, dynamic>> domains = [
      {'label': 'youtube.com', 'emoji': '▶️'},
      {'label': 'instagram.com', 'emoji': '📸'},
      {'label': 'tiktok.com', 'emoji': '🎵'},
      {'label': 'facebook.com', 'emoji': '👤'},
      {'label': 'snapchat.com', 'emoji': '👻'},
      {'label': 'linkedin.com', 'emoji': '💼'},
    ];

    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: _isBrowserProtectionEnabled
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFF5F5F5),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _isBrowserProtectionEnabled
                        ? const Color(0xFF58CC02)
                        : const Color(0xFFCCCCCC),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.public_off_rounded,
                  color: _isBrowserProtectionEnabled
                      ? const Color(0xFF58CC02)
                      : const Color(0xFFCCCCCC),
                  size: 20.r,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Browser Protection',
                      style: GoogleFonts.outfit(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF3C3C3C),
                      ),
                    ),
                    Text(
                      'Blocks blocked sites even when your child uses Chrome, Firefox, or Safari',
                      style: GoogleFonts.outfit(
                        fontSize: 11.sp,
                        color: const Color(0xFF777777),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _isBrowserProtectionEnabled,
                onChanged: (v) => _validateAction(() async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('is_browser_protection_enabled', v);
                  setState(() => _isBrowserProtectionEnabled = v);
                }),
                activeColor: const Color(0xFF58CC02),
              ),
            ],
          ),
          if (_isBrowserProtectionEnabled) ...[
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FFF4),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: const Color(0xFF58CC02).withOpacity(0.3), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🛡️ Sites blocked in all browsers:',
                    style: GoogleFonts.outfit(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF3B8A02),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 6.h,
                    children: domains.map((d) => Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: const Color(0xFF58CC02), width: 1.5),
                      ),
                      child: Text(
                        '${d['emoji']} ${d['label']}',
                        style: GoogleFonts.outfit(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF3C3C3C),
                        ),
                      ),
                    )).toList(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInterventionSettings() {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: Color(0xFFF57C00)),
              SizedBox(width: 12.w),
              Text(
                'Shield Timer',
                style: GoogleFonts.outfit(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF3C3C3C),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'How many seconds does your child get to say goodbye before the app closes?',
            style: GoogleFonts.outfit(
              fontSize: 12.sp,
              color: const Color(0xFF777777),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16.h),
          _buildBlockDelayPicker(),
        ],
      ),
    );
  }

  Widget _buildBlockDelayPicker() {
    final List<int> options = [0, 3, 5, 10];
    return Row(
      children: options.asMap().entries.map((entry) {
        final int idx = entry.key;
        final int secs = entry.value;
        final bool isSelected = _blockDelay == secs;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: idx == 0 ? 0 : 8.w),
            child: Playful3DButton(
              height: 44.h,
              borderRadius: 12,
              backgroundColor: isSelected ? const Color(0xFFFF9800) : Colors.white,
              shadowColor: isSelected ? const Color(0xFFE65100) : const Color(0xFFE5E5E5),
              onPressed: () => _validateAction(() async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('block_delay_seconds', secs);
                setState(() => _blockDelay = secs);
              }),
              child: Text(
                secs == 0 ? 'Instant' : '${secs}s',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w900,
                  color: isSelected ? Colors.white : const Color(0xFF3C3C3C),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: Playful3DCard(
            borderRadius: 24,
            backgroundColor: Colors.white,
            borderColor: const Color(0xFF3C3C3C),
            shadowColor: const Color(0xFFE5E5E5),
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.shield_moon_rounded, color: const Color(0xFF58CC02), size: 28.r),
                    const Icon(Icons.arrow_right_alt_rounded, color: Color(0xFF58CC02), size: 20),
                  ],
                ),
                SizedBox(height: 16.h),
                AnimatedCount(
                  count: _shortsBlockedCount,
                  style: GoogleFonts.outfit(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF3C3C3C),
                  ),
                ),
                Text(
                  'Apps Stopped',
                  style: GoogleFonts.outfit(
                    fontSize: 12.sp,
                    color: const Color(0xFF777777),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Playful3DCard(
            borderRadius: 24,
            backgroundColor: Colors.white,
            borderColor: const Color(0xFF3C3C3C),
            shadowColor: const Color(0xFFE5E5E5),
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.access_time_filled_rounded, color: const Color(0xFFFF9800), size: 28.r),
                  ],
                ),
                SizedBox(height: 16.h),
                Text(
                  '~${(_shortsBlockedCount * 0.5).toStringAsFixed(1)}',
                  style: GoogleFonts.outfit(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF3C3C3C),
                  ),
                ),
                Text(
                  'Minutes Saved',
                  style: GoogleFonts.outfit(
                    fontSize: 12.sp,
                    color: const Color(0xFF777777),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsSection() {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Protection History',
                style: GoogleFonts.outfit(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF3C3C3C),
                ),
              ),
              const Icon(Icons.show_chart_rounded, color: Color(0xFF777777)),
            ],
          ),
          SizedBox(height: 20.h),
          const FocusChart(),
        ],
      ),
    );
  }

  Widget _buildCuriousModePromo() {
    final bool isBreakActive = _curiousEndTime > DateTime.now().millisecondsSinceEpoch;
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/bolt_3d.png',
                width: 32.r,
                height: 32.r,
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Temporary Break',
                      style: GoogleFonts.outfit(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF3C3C3C),
                      ),
                    ),
                    Text(
                      'Let your child use these apps for a short, timed session. The shield turns back on automatically!',
                      style: GoogleFonts.outfit(
                        fontSize: 12.sp,
                        color: const Color(0xFF777777),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildBreakDurationPicker(),
          SizedBox(height: 20.h),
          Playful3DButton(
            onPressed: isBreakActive
              ? null
              : () async {
                  final prefs = await SharedPreferences.getInstance();
                  final endTime = DateTime.now().millisecondsSinceEpoch + (_breakDuration * 60 * 1000);
                  await prefs.setInt('curious_mode_end_time', endTime);
                  _loadStats();
                  _startCuriousTimer();
                },
            backgroundColor: isBreakActive ? const Color(0xFFE5E5E5) : const Color(0xFF0288D1),
            shadowColor: isBreakActive ? const Color(0xFFCCCCCC) : const Color(0xFF01579B),
            child: Text(
              isBreakActive ? 'Break in Progress' : 'Start Timed Break ⏱️',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakDurationPicker() {
    final List<int> options = [5, 10, 15, 30, 60];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: options.map((mins) {
        final bool isSelected = _breakDuration == mins;
        return Playful3DButton(
          width: 56.w,
          height: 42.h,
          borderRadius: 12,
          backgroundColor: isSelected ? const Color(0xFF0288D1) : Colors.white,
          shadowColor: isSelected ? const Color(0xFF01579B) : const Color(0xFFE5E5E5),
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setInt('break_duration_minutes', mins);
            setState(() => _breakDuration = mins);
          },
          child: Text(
            '${mins}m',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 13.sp,
              fontWeight: FontWeight.w900,
              color: isSelected ? Colors.white : const Color(0xFF3C3C3C),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPermissionWizard() {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: const Color(0xFFFFF9E6), // Playful soft yellow
      borderColor: const Color(0xFFFFC000), // Yellow border
      shadowColor: const Color(0xFFE0A000), // Yellow shadow
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Playful Mascot (Cute 3D security owl mascot)
              ClipRRect(
                borderRadius: BorderRadius.circular(30.r),
                child: Image.asset(
                  'assets/images/owl_mascot_3d.png',
                  width: 60.r,
                  height: 60.r,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 14.w),
              // Speech bubble
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: const Color(0xFF3C3C3C), width: 2),
                      ),
                      child: Text(
                        'System Guard needs power! ⚡',
                        style: GoogleFonts.outfit(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF3C3C3C),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 12.w),
                      child: CustomPaint(
                        size: const Size(10, 8),
                        painter: BubbleTrianglePainter(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            'Focus Pulse needs permission to notice when blocked social apps are opened and automatically close them.',
            style: GoogleFonts.outfit(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF777777),
              height: 1.4,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFE5E5E5), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '💡 Simple Fix for Restricted Settings (Android 13+):',
                  style: GoogleFonts.outfit(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFF9800),
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  '1. Open Settings -> Apps -> Focus Pulse\n2. Tap the three dots at the top right and select "Allow restricted settings"\n3. Come back here and tap "ACTIVATE GUARD" below.',
                  style: GoogleFonts.outfit(
                    fontSize: 11.sp,
                    color: const Color(0xFF777777),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Playful3DButton(
            onPressed: () => _serviceManager.openAccessibilitySettings(),
            backgroundColor: const Color(0xFF58CC02),
            shadowColor: const Color(0xFF3C8B01),
            child: Text(
              'ACTIVATE GUARD NOW 🛡️',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 14.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFocusTip() {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      child: Row(
        children: [
          const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 28),
          SizedBox(width: 16.w),
          Expanded(
            child: Text(
              _currentQuote,
              style: GoogleFonts.outfit(
                fontSize: 13.sp,
                fontStyle: FontStyle.italic,
                color: const Color(0xFF777777),
                height: 1.4,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityNotice() {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user_rounded, color: Color(0xFF58CC02)),
              SizedBox(width: 12.w),
              Text(
                'Safe & Private',
                style: GoogleFonts.outfit(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF3C3C3C),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'We care about your privacy! Focus Pulse only notices when blocked apps are opened so it can close them. We never collect, save, or share any personal data.',
            style: GoogleFonts.outfit(
              fontSize: 13.sp,
              color: const Color(0xFF777777),
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Smart Schedules ────────────────────────────────────────────────────────

  String _fmtTime(int hour, int min) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final ampm = hour < 12 ? 'AM' : 'PM';
    final m = min.toString().padLeft(2, '0');
    return '$h:$m $ampm';
  }

  Future<void> _pickTime({
    required String prefKeyHour,
    required String prefKeyMin,
    required int initialHour,
    required int initialMin,
    required Function(int h, int m) onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialHour, minute: initialMin),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          timePickerTheme: TimePickerThemeData(
            backgroundColor: Colors.white,
            hourMinuteShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          colorScheme: const ColorScheme.light(primary: Color(0xFF58CC02)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(prefKeyHour, picked.hour);
      await prefs.setInt(prefKeyMin, picked.minute);
      onPicked(picked.hour, picked.minute);
    }
  }

  Widget _buildSmartSchedules() {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule_rounded, color: Color(0xFF7C4DFF), size: 24),
              SizedBox(width: 12.w),
              Text(
                'Smart Schedules',
                style: GoogleFonts.outfit(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF3C3C3C),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'Automatically block apps at set times — no manual switching needed!',
            style: GoogleFonts.outfit(
              fontSize: 12.sp,
              color: const Color(0xFF777777),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20.h),

          // ── Homework Shield ─────────────────────────────────────────────
          _buildScheduleRow(
            emoji: '📚',
            title: 'Homework Shield',
            subtitle: 'Blocks apps during homework time',
            isEnabled: _isHomeworkShieldEnabled,
            onToggle: (v) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('homework_shield_enabled', v);
              setState(() => _isHomeworkShieldEnabled = v);
              _checkSchedules();
            },
            timeWidgets: _isHomeworkShieldEnabled
                ? Row(
                    children: [
                      _buildTimeChip(
                        label: 'From',
                        time: _fmtTime(_homeworkStartHour, _homeworkStartMin),
                        color: const Color(0xFF7C4DFF),
                        onTap: () => _pickTime(
                          prefKeyHour: 'hw_start_hour',
                          prefKeyMin: 'hw_start_min',
                          initialHour: _homeworkStartHour,
                          initialMin: _homeworkStartMin,
                          onPicked: (h, m) => setState(() {
                            _homeworkStartHour = h;
                            _homeworkStartMin = m;
                          }),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      _buildTimeChip(
                        label: 'To',
                        time: _fmtTime(_homeworkEndHour, _homeworkEndMin),
                        color: const Color(0xFF7C4DFF),
                        onTap: () => _pickTime(
                          prefKeyHour: 'hw_end_hour',
                          prefKeyMin: 'hw_end_min',
                          initialHour: _homeworkEndHour,
                          initialMin: _homeworkEndMin,
                          onPicked: (h, m) => setState(() {
                            _homeworkEndHour = h;
                            _homeworkEndMin = m;
                          }),
                        ),
                      ),
                    ],
                  )
                : null,
          ),

          SizedBox(height: 16.h),

          // ── Bedtime Guard ───────────────────────────────────────────────
          _buildScheduleRow(
            emoji: '🌙',
            title: 'Bedtime Guard',
            subtitle: 'Blocks apps during sleep hours',
            isEnabled: _isBedtimeGuardEnabled,
            onToggle: (v) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('bedtime_guard_enabled', v);
              setState(() => _isBedtimeGuardEnabled = v);
              _checkSchedules();
            },
            timeWidgets: _isBedtimeGuardEnabled
                ? Row(
                    children: [
                      _buildTimeChip(
                        label: 'From',
                        time: _fmtTime(_bedtimeStartHour, _bedtimeStartMin),
                        color: const Color(0xFF1565C0),
                        onTap: () => _pickTime(
                          prefKeyHour: 'bed_start_hour',
                          prefKeyMin: 'bed_start_min',
                          initialHour: _bedtimeStartHour,
                          initialMin: _bedtimeStartMin,
                          onPicked: (h, m) => setState(() {
                            _bedtimeStartHour = h;
                            _bedtimeStartMin = m;
                          }),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      _buildTimeChip(
                        label: 'To',
                        time: _fmtTime(_bedtimeEndHour, _bedtimeEndMin),
                        color: const Color(0xFF1565C0),
                        onTap: () => _pickTime(
                          prefKeyHour: 'bed_end_hour',
                          prefKeyMin: 'bed_end_min',
                          initialHour: _bedtimeEndHour,
                          initialMin: _bedtimeEndMin,
                          onPicked: (h, m) => setState(() {
                            _bedtimeEndHour = h;
                            _bedtimeEndMin = m;
                          }),
                        ),
                      ),
                    ],
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleRow({
    required String emoji,
    required String title,
    required String subtitle,
    required bool isEnabled,
    required Function(bool) onToggle,
    Widget? timeWidgets,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(emoji, style: TextStyle(fontSize: 20.sp)),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF3C3C3C),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.outfit(
                      fontSize: 11.sp,
                      color: const Color(0xFF777777),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: isEnabled,
              onChanged: onToggle,
              activeColor: const Color(0xFF58CC02),
            ),
          ],
        ),
        if (isEnabled && timeWidgets != null) ...[
          SizedBox(height: 10.h),
          timeWidgets,
        ],
      ],
    );
  }

  Widget _buildTimeChip({
    required String label,
    required String time,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 10.sp,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              time,
              style: GoogleFonts.outfit(
                fontSize: 14.sp,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class BubbleTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF3C3C3C)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BubbleTriangleLeftPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Fill color (matches white cream speech bubble bg)
    final fillPaint = Paint()
      ..color = const Color(0xFFFAF9F6)
      ..style = PaintingStyle.fill;

    // Stroke color (matches text border)
    final strokePaint = Paint()
      ..color = const Color(0xFF3C3C3C)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width, size.height);

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
