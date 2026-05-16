import 'dart:async';
import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';
import 'package:flutter_accessibility_service/accessibility_event.dart';
import 'package:flutter_accessibility_service/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'stats_service.dart';

class AccessibilityServiceManager {
  static const String _isBlockingEnabledKey = 'is_blocking_enabled';
  static const String _isYoutubeShieldKey = 'is_youtube_shield_active';
  static const String _isInstagramShieldKey = 'is_instagram_shield_active';
  static const String _isFacebookShieldKey = 'is_facebook_shield_active';
  static const String _isTikTokShieldKey = 'is_tiktok_shield_active';
  static const String _isSnapchatShieldKey = 'is_snapchat_shield_active';
  static const String _isLinkedinShieldKey = 'is_linkedin_shield_active';
  static const String _curiousEndTimeKey = 'curious_mode_end_time';
  static const String _blockDelaySecondsKey = 'block_delay_seconds';

  StreamSubscription<AccessibilityEvent>? _subscription;
  Timer? _blockTimer;
  String? _lastMonitoredPackage;
  final _onBlockedController = StreamController<int>.broadcast();

  Stream<int> get onBlocked => _onBlockedController.stream;

  Future<void> startService() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    final isServiceEnabled = await FlutterAccessibilityService.isAccessibilityPermissionEnabled();
    if (!isServiceEnabled) return;

    final prefs = await SharedPreferences.getInstance();
    
    _subscription?.cancel();
    _subscription = FlutterAccessibilityService.accessStream.listen((event) async {
      final packageName = event.packageName ?? '';
      final bool isYoutube = packageName == 'com.google.android.youtube';
      final bool isInstagram = packageName == 'com.instagram.android';
      final bool isFacebook = packageName == 'com.facebook.katana' || packageName == 'com.facebook.lite';
      final bool isTikTok = packageName == 'com.zhiliaoapp.musically' || packageName == 'com.ss.android.ugc.aweme';
      final bool isSnapchat = packageName == 'com.snapchat.android';
      final bool isLinkedin = packageName == 'com.linkedin.android';

      final bool isMonitoredApp = isYoutube || isInstagram || isFacebook || isTikTok || isSnapchat || isLinkedin;

      if (!isMonitoredApp) {
        if (_lastMonitoredPackage != null && packageName != _lastMonitoredPackage) {
          _blockTimer?.cancel();
          _blockTimer = null;
          _lastMonitoredPackage = null;
        }
        return;
      }

      _lastMonitoredPackage = packageName;

      // Check Global Blocker
      bool isEnabled = prefs.getBool(_isBlockingEnabledKey) ?? true;
      if (!isEnabled) return;
      
      // Check Curious Mode (Break)
      final int endTime = prefs.getInt(_curiousEndTimeKey) ?? 0;
      if (DateTime.now().millisecondsSinceEpoch < endTime) {
        _blockTimer?.cancel();
        _blockTimer = null;
        return;
      }

      bool shouldBlock = false;
      String appType = 'other';
      final text = event.text?.toLowerCase() ?? '';
      final nodeId = event.nodeId?.toLowerCase() ?? '';

      // YouTube Detection
      if (isYoutube) {
        final bool isYoutubeShield = prefs.getBool(_isYoutubeShieldKey) ?? true;
        if (!isYoutubeShield) return;
        appType = 'youtube';
        final List<String> youtubeIdentifiers = ['shorts', 'reel_player', 'shorts_player', 'reel_container', 'reel_recycler'];
        if (youtubeIdentifiers.any((id) => text.contains(id) || nodeId.contains(id))) shouldBlock = true;
      }

      // Instagram Detection
      if (isInstagram) {
        final bool isInstagramShield = prefs.getBool(_isInstagramShieldKey) ?? true;
        if (!isInstagramShield) return;
        appType = 'instagram';
        final List<String> instagramIdentifiers = ['reels', 'clips', 'clips_viewer', 'clips_video_container', 'reels_tab_layout'];
        if (instagramIdentifiers.any((id) => text.contains(id) || nodeId.contains(id))) shouldBlock = true;
      }

      // Facebook Detection
      if (isFacebook) {
        final bool isFacebookShield = prefs.getBool(_isFacebookShieldKey) ?? true;
        if (!isFacebookShield) return;
        appType = 'facebook';
        final List<String> facebookIdentifiers = ['reel', 'reel_player', 'short_video', 'reels_tray', 'reels_video_view'];
        if (facebookIdentifiers.any((id) => text.contains(id) || nodeId.contains(id))) shouldBlock = true;
      }

      // TikTok Detection
      if (isTikTok) {
        final bool isTikTokShield = prefs.getBool(_isTikTokShieldKey) ?? true;
        if (!isTikTokShield) return;
        appType = 'tiktok';
        shouldBlock = true; 
      }

      // Snapchat Detection
      if (isSnapchat) {
        final bool isSnapchatShield = prefs.getBool(_isSnapchatShieldKey) ?? true;
        if (!isSnapchatShield) return;
        appType = 'snapchat';
        if (text.contains('spotlight') || nodeId.contains('spotlight')) shouldBlock = true;
      }

      // LinkedIn Detection
      if (isLinkedin) {
        final bool isLinkedinShield = prefs.getBool(_isLinkedinShieldKey) ?? true;
        if (!isLinkedinShield) return;
        appType = 'linkedin';
        if (text.contains('video') || nodeId.contains('video')) shouldBlock = true;
      }

      if (shouldBlock) {
        if (_blockTimer == null) {
          final int delay = prefs.getInt(_blockDelaySecondsKey) ?? 0;
          if (delay == 0) {
            _executeBlock(appType, prefs);
          } else {
            _blockTimer = Timer(Duration(seconds: delay), () {
              _executeBlock(appType, prefs);
              _blockTimer = null;
            });
          }
        }
      } else {
        // IMPORTANT: We only cancel the timer if the user HAS NATURALLY transitioned away from a blocked app.
        // If they are still in a social media app but the UI is noisy, we let the timer complete.
      }
    });
  }

  Future<void> _executeBlock(String appType, SharedPreferences prefs) async {
    await FlutterAccessibilityService.performGlobalAction(GlobalAction.globalActionBack);
    await StatsService.incrementBlockedCount(appType);
    final updatedTotal = prefs.getInt('shorts_blocked_count') ?? 0;
    _onBlockedController.add(updatedTotal);
  }

  void stopService() {
    _subscription?.cancel();
    _subscription = null;
  }

  Future<bool> isServiceEnabled() async {
    return await FlutterAccessibilityService.isAccessibilityPermissionEnabled();
  }

  Future<void> openAccessibilitySettings() async {
    await FlutterAccessibilityService.requestAccessibilityPermission();
  }
}
