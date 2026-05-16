import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/accessibility_service.dart';
import '../services/purchase_service.dart';
import '../widgets/glass_card.dart';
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
  
  // Curious Mode (Breaks)
  int _curiousEndTime = 0;
  Timer? _curiousTimer;
  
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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    _bannerAd?.dispose();
    _curiousTimer?.cancel();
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
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Text(
          'Deep Focus Challenge',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Solve to modify focus settings:',
              style: GoogleFonts.outfit(color: Colors.white70),
            ),
            SizedBox(height: 20.h),
            Text(
              '$a + $b = ?',
              style: GoogleFonts.outfit(fontSize: 28.sp, fontWeight: FontWeight.w800, color: const Color(0xFF6C63FF)),
            ),
            SizedBox(height: 20.h),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Your answer...',
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.outfit(color: Colors.white30)),
          ),
          ElevatedButton(
            onPressed: () {
              if (int.tryParse(controller.text) == correctAnswer) {
                solved = true;
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Incorrect answer! Stay focused.')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: const Text('Unlock', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return solved;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0D0B14), Color(0xFF010002)],
                ),
              ),
            ),
          ),
          
          Positioned(
            top: -50.h,
            right: -80.w,
            child: Container(
              width: 350.r,
              height: 350.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF8B5CF6).withOpacity(0.2),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),

          SafeArea(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              children: [
                _buildHeader(),
                SizedBox(height: 12.h),
                if (_curiousEndTime > DateTime.now().millisecondsSinceEpoch) _buildCuriousStatusPill(),
                SizedBox(height: 20.h),
                _buildStatusCard(),
                SizedBox(height: 24.h),
                _buildDeepFocusCard(),
                SizedBox(height: 24.h),
                _buildShieldSettings(),
                SizedBox(height: 24.h),
                _buildStatsRow(),
                SizedBox(height: 24.h),
                _buildInterventionSettings(),
                SizedBox(height: 24.h),
                _buildAnalyticsSection(),
                if (!_isPremium) ...[
                  SizedBox(height: 24.h),
                  _buildCuriousModePromo(),
                ],
                SizedBox(height: 24.h),
                if (!_isServiceEnabled) _buildPermissionWizard(),
                SizedBox(height: 16.h),
                _buildSecurityNotice(),
                SizedBox(height: 24.h),
                _buildFocusTip(),
                SizedBox(height: 100.h),
              ],
            ),
          ),
        ],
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
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              'Your digital shield is armed',
              style: GoogleFonts.outfit(
                fontSize: 14.sp,
                color: Colors.white54,
                fontWeight: FontWeight.w400,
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
              icon: const Icon(Icons.help_outline_rounded, color: Colors.white54, size: 24),
            ),
            SizedBox(width: 8.w),
            if (!_isPremium)
              _buildPremiumPill()
            else
              const Icon(Icons.verified_rounded, color: Colors.amberAccent, size: 32),
          ],
        ),
      ],
    );
  }

  Widget _buildCuriousStatusPill() {
    final remaining = _curiousEndTime - DateTime.now().millisecondsSinceEpoch;
    final minutes = (remaining / 60000).floor();
    final seconds = ((remaining % 60000) / 1000).floor();
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.blueAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, color: Colors.blueAccent, size: 16),
          SizedBox(width: 8.w),
          Text(
            'BREAK ACTIVE: ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: GoogleFonts.outfit(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.blueAccent),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumPill() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PremiumScreen(purchaseService: widget.purchaseService)),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFACC15).withOpacity(0.25),
              blurRadius: 15,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.white, size: 18),
            SizedBox(width: 6.w),
            Text(
              'PLUS',
              style: GoogleFonts.outfit(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.98, end: 1.0).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
      ),
      child: GlassCard(
        borderRadius: 28,
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 18.h),
        gradientColors: [
          _isServiceEnabled ? Colors.greenAccent.withOpacity(0.12) : Colors.redAccent.withOpacity(0.12),
          _isServiceEnabled ? Colors.greenAccent.withOpacity(0.04) : Colors.redAccent.withOpacity(0.04),
        ],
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
                    color: _isServiceEnabled ? Colors.greenAccent : Colors.redAccent,
                    boxShadow: [
                      BoxShadow(
                        color: _isServiceEnabled 
                            ? Colors.greenAccent.withOpacity(0.4) 
                            : Colors.redAccent.withOpacity(0.4),
                        blurRadius: 10,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                ),
                SizedBox(width: 16.w),
                Text(
                  _isServiceEnabled ? 'SHIELD ACTIVE' : 'SYSTEM INACTIVE',
                  style: GoogleFonts.outfit(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: _isServiceEnabled ? Colors.greenAccent : Colors.redAccent,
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
              activeColor: Colors.greenAccent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeepFocusCard() {
    return GlassCard(
      borderRadius: 28,
      padding: EdgeInsets.all(20.r),
      gradientColors: [
        _isDeepFocusActive ? const Color(0xFF6C63FF).withOpacity(0.2) : Colors.white.withOpacity(0.05),
        _isDeepFocusActive ? const Color(0xFF6C63FF).withOpacity(0.05) : Colors.transparent,
      ],
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                _isDeepFocusActive ? Icons.lock_rounded : Icons.lock_open_rounded,
                color: _isDeepFocusActive ? const Color(0xFF6C63FF) : Colors.white30,
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Deep Focus Mode',
                      style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      'Enable settings lock to prevent impulsive changes.',
                      style: GoogleFonts.outfit(fontSize: 12.sp, color: Colors.white54),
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
                      const SnackBar(content: Text('Settings Lock armed. Solve math to disable.')),
                    );
                  }
                },
                activeColor: const Color(0xFF6C63FF),
              ),
            ],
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
          'Shield Configuration',
          style: GoogleFonts.outfit(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        SizedBox(height: 16.h),
        _buildShieldRow([
          _shieldData(Icons.video_library_rounded, 'YouTube', _isYoutubeShield, const Color(0xFFFF0000), 'is_youtube_shield_active'),
          _shieldData(Icons.camera_alt_rounded, 'Instagram', _isInstagramShield, const Color(0xFFE1306C), 'is_instagram_shield_active'),
        ]),
        SizedBox(height: 12.h),
        _buildShieldRow([
          _shieldData(Icons.facebook_rounded, 'Facebook', _isFacebookShield, const Color(0xFF1877F2), 'is_facebook_shield_active'),
          _shieldData(Icons.music_note_rounded, 'TikTok', _isTikTokShield, const Color(0xFF00F2EA), 'is_tiktok_shield_active'),
        ]),
        SizedBox(height: 12.h),
        _buildShieldRow([
          _shieldData(Icons.snapchat_rounded, 'Snapchat', _isSnapchatShield, const Color(0xFFFFFC00), 'is_snapchat_shield_active'),
          _shieldData(Icons.work_rounded, 'LinkedIn', _isLinkedinShield, const Color(0xFF0077B5), 'is_linkedin_shield_active'),
        ]),
      ],
    );
  }

  Widget _buildShieldRow(List<Map<String, dynamic>> items) {
    return Row(
      children: items.map((item) {
        final bool isLast = items.last == item;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 12.w),
            child: _buildShieldToggle(
              icon: item['icon'],
              label: item['label'],
              value: item['value'],
              color: item['color'],
              onChanged: (v) => _validateAction(() async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool(item['key'], v);
                _checkServiceStatus();
              }),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInterventionSettings() {
    return GlassCard(
      borderRadius: 28,
      padding: EdgeInsets.all(20.r),
      gradientColors: [Colors.orangeAccent.withOpacity(0.1), Colors.orangeAccent.withOpacity(0.02)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: Colors.orangeAccent),
              SizedBox(width: 12.w),
              Text(
                'Intelligent Intervention',
                style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'Grace period before closing (seconds):',
            style: GoogleFonts.outfit(fontSize: 12.sp, color: Colors.white70),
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: options.map((secs) {
        final bool isSelected = _blockDelay == secs;
        return GestureDetector(
          onTap: () => _validateAction(() async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setInt('block_delay_seconds', secs);
            setState(() => _blockDelay = secs);
          }),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: isSelected ? Colors.orangeAccent : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: isSelected ? Colors.transparent : Colors.white12),
            ),
            child: Text(
              isSelected && secs == 0 ? 'Instant' : '${secs}s',
              style: GoogleFonts.outfit(
                fontSize: 13.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.black : Colors.white54,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildShieldToggle({
    required IconData icon,
    required String label,
    required bool value,
    required Color color,
    required ValueChanged<bool> onChanged,
  }) {
    return GlassCard(
      borderRadius: 24,
      padding: EdgeInsets.all(16.r),
      child: Column(
        children: [
          Icon(icon, color: value ? color : Colors.white24, size: 24.r),
          SizedBox(height: 12.h),
          Text(
            label,
            style: GoogleFonts.outfit(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          SizedBox(height: 8.h),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: color,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: GlassCard(
            borderRadius: 28,
            padding: EdgeInsets.all(24.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.shield_moon_rounded, color: const Color(0xFF8B5CF6), size: 28.r),
                    const Icon(Icons.arrow_right_alt_rounded, color: Colors.greenAccent, size: 20),
                  ],
                ),
                SizedBox(height: 16.h),
                AnimatedCount(
                  count: _shortsBlockedCount,
                  style: GoogleFonts.outfit(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Distractions Blocked',
                  style: GoogleFonts.outfit(
                    fontSize: 12.sp,
                    color: Colors.white54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: GlassCard(
            borderRadius: 28,
            padding: EdgeInsets.all(24.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.access_time_filled_rounded, color: const Color(0xFFFF6B6B), size: 28.r),
                  ],
                ),
                SizedBox(height: 16.h),
                Text(
                  '~${(_shortsBlockedCount * 0.5).toStringAsFixed(1)}',
                  style: GoogleFonts.outfit(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Minutes Saved',
                  style: GoogleFonts.outfit(
                    fontSize: 12.sp,
                    color: Colors.white54,
                    fontWeight: FontWeight.w500,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Weekly Performance',
              style: GoogleFonts.outfit(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const Icon(Icons.show_chart_rounded, color: Colors.white24),
          ],
        ),
        SizedBox(height: 20.h),
        const FocusChart(),
      ],
    );
  }

  Widget _buildCuriousModePromo() {
    return GlassCard(
      borderRadius: 28,
      padding: EdgeInsets.all(24.r),
      gradientColors: [Colors.blueAccent.withOpacity(0.15), Colors.blueAccent.withOpacity(0.05)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: Colors.blueAccent, size: 32),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Curious Mode',
                      style: GoogleFonts.outfit(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      'Conscious break duration:',
                      style: GoogleFonts.outfit(fontSize: 13.sp, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildBreakDurationPicker(),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _curiousEndTime > DateTime.now().millisecondsSinceEpoch 
                ? null 
                : () async {
                    final prefs = await SharedPreferences.getInstance();
                    final endTime = DateTime.now().millisecondsSinceEpoch + (_breakDuration * 60 * 1000);
                    await prefs.setInt('curious_mode_end_time', endTime);
                    _loadStats();
                    _startCuriousTimer();
                  },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.white10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                padding: EdgeInsets.symmetric(vertical: 14.h),
              ),
              child: Text(
                _curiousEndTime > DateTime.now().millisecondsSinceEpoch ? 'Break in Progress' : 'Start Break Now',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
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
        return GestureDetector(
          onTap: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setInt('break_duration_minutes', mins);
            setState(() => _breakDuration = mins);
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: isSelected ? Colors.blueAccent : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: isSelected ? Colors.transparent : Colors.white12),
            ),
            child: Text(
              '${mins}m',
              style: GoogleFonts.outfit(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.white54,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPermissionWizard() {
    return GlassCard(
      borderRadius: 28,
      padding: EdgeInsets.all(20.r),
      gradientColors: [Colors.orangeAccent.withOpacity(0.15), Colors.orangeAccent.withOpacity(0.05)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
              SizedBox(width: 12.w),
              Text(
                'Complete Setup',
                style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'The blocker needs Accessibility power to defend you against addictive content.',
            style: GoogleFonts.outfit(fontSize: 13.sp, color: Colors.white70),
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '💡 Android 13+ "Restricted Setting" Fix:',
                  style: GoogleFonts.outfit(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.orangeAccent),
                ),
                SizedBox(height: 4.h),
                Text(
                  '1. Go to App Info (Settings > Apps > Focus Pulse)\n2. Tap the ⋮ menu (top right) → "Allow restricted settings"\n3. Now grant the permission below.',
                  style: GoogleFonts.outfit(fontSize: 11.sp, color: Colors.white54, height: 1.4),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _serviceManager.openAccessibilitySettings(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              ),
              child: const Text('Grant Power Now', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFocusTip() {
    return GlassCard(
      borderRadius: 28,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      child: Row(
        children: [
          const Icon(Icons.local_fire_department_rounded, color: Colors.orangeAccent, size: 28),
          SizedBox(width: 20.w),
          Expanded(
            child: Text(
              _currentQuote,
              style: GoogleFonts.outfit(
                fontSize: 14.sp,
                fontStyle: FontStyle.italic,
                color: Colors.white70,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityNotice() {
    return GlassCard(
      borderRadius: 28,
      padding: EdgeInsets.all(24.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user_rounded, color: Colors.blueAccent),
              SizedBox(width: 12.w),
              Text(
                'Security & Privacy',
                style: GoogleFonts.outfit(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'Your privacy is our priority. Focus Pulse uses Accessibility permissions only to detect and navigate away from short-form content. We never collect personal data or monitor your other apps.',
            style: GoogleFonts.outfit(
              fontSize: 13.sp,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
  Map<String, dynamic> _shieldData(IconData icon, String label, bool value, Color color, String key) {
    return {'icon': icon, 'label': label, 'value': value, 'color': color, 'key': key};
  }
}
