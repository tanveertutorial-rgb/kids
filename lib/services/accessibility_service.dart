import 'dart:async';
import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';
import 'package:flutter_accessibility_service/accessibility_event.dart';
import 'package:flutter_accessibility_service/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'stats_service.dart';

class AccessibilityServiceManager {
  static const String _isBlockingEnabledKey    = 'is_blocking_enabled';
  static const String _isYoutubeShieldKey       = 'is_youtube_shield_active';
  static const String _isInstagramShieldKey     = 'is_instagram_shield_active';
  static const String _isFacebookShieldKey      = 'is_facebook_shield_active';
  static const String _isTikTokShieldKey        = 'is_tiktok_shield_active';
  static const String _isSnapchatShieldKey      = 'is_snapchat_shield_active';
  static const String _isLinkedinShieldKey      = 'is_linkedin_shield_active';
  static const String _curiousEndTimeKey        = 'curious_mode_end_time';
  static const String _blockDelaySecondsKey     = 'block_delay_seconds';
  static const String _isBrowserProtectionKey  = 'is_browser_protection_enabled';

  // ─── Browser packages we monitor for URL-bar changes ─────────────────────
  static const Set<String> _browserPackages = {
    'com.android.chrome',
    'com.chrome.beta',
    'com.chrome.dev',
    'org.mozilla.firefox',
    'org.mozilla.focus',
    'com.sec.android.app.sbrowser',        // Samsung Internet
    'com.microsoft.emmx',                  // Edge
    'com.opera.browser',
    'com.brave.browser',
    'com.duckduckgo.mobile.android',
  };

  // ─── Blocked domain keywords mapped to each shield pref key ──────────────
  static const Map<String, String> _domainToShieldKey = {
    'youtube.com':     'is_youtube_shield_active',
    'youtu.be':        'is_youtube_shield_active',
    'instagram.com':   'is_instagram_shield_active',
    'tiktok.com':      'is_tiktok_shield_active',
    'vm.tiktok.com':   'is_tiktok_shield_active',
    'facebook.com':    'is_facebook_shield_active',
    'fb.com':          'is_facebook_shield_active',
    'fb.watch':        'is_facebook_shield_active',
    'snapchat.com':    'is_snapchat_shield_active',
    'linkedin.com':    'is_linkedin_shield_active',
  };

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

      // ── Browser Bypass Protection ─────────────────────────────────────────
      if (_browserPackages.contains(packageName)) {
        await _handleBrowserEvent(event, packageName, prefs);
        return;
      }

      // ── App-level blocking (original logic) ───────────────────────────────
      final bool isYoutube   = packageName == 'com.google.android.youtube';
      final bool isInstagram = packageName == 'com.instagram.android';
      final bool isFacebook  = packageName == 'com.facebook.katana' || packageName == 'com.facebook.lite';
      final bool isTikTok    = packageName == 'com.zhiliaoapp.musically' || packageName == 'com.ss.android.ugc.aweme';
      final bool isSnapchat  = packageName == 'com.snapchat.android';
      final bool isLinkedin  = packageName == 'com.linkedin.android';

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
      final text   = event.text?.toLowerCase() ?? '';
      final nodeId = event.nodeId?.toLowerCase() ?? '';

      if (isYoutube) {
        if (!(prefs.getBool(_isYoutubeShieldKey) ?? true)) return;
        appType = 'youtube';
        final ids = ['shorts', 'reel_player', 'shorts_player', 'reel_container', 'reel_recycler'];
        if (ids.any((id) => text.contains(id) || nodeId.contains(id))) shouldBlock = true;
      }

      if (isInstagram) {
        if (!(prefs.getBool(_isInstagramShieldKey) ?? true)) return;
        appType = 'instagram';
        final ids = ['reels', 'clips', 'clips_viewer', 'clips_video_container', 'reels_tab_layout'];
        if (ids.any((id) => text.contains(id) || nodeId.contains(id))) shouldBlock = true;
      }

      if (isFacebook) {
        if (!(prefs.getBool(_isFacebookShieldKey) ?? true)) return;
        appType = 'facebook';
        final ids = ['reel', 'reel_player', 'short_video', 'reels_tray', 'reels_video_view'];
        if (ids.any((id) => text.contains(id) || nodeId.contains(id))) shouldBlock = true;
      }

      if (isTikTok) {
        if (!(prefs.getBool(_isTikTokShieldKey) ?? true)) return;
        appType = 'tiktok';
        shouldBlock = true;
      }

      if (isSnapchat) {
        if (!(prefs.getBool(_isSnapchatShieldKey) ?? true)) return;
        appType = 'snapchat';
        if (text.contains('spotlight') || nodeId.contains('spotlight')) shouldBlock = true;
      }

      if (isLinkedin) {
        if (!(prefs.getBool(_isLinkedinShieldKey) ?? true)) return;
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
      }
    });
  }

  // ─── Browser Bypass Protection Logic ─────────────────────────────────────
  Future<void> _handleBrowserEvent(
    AccessibilityEvent event,
    String packageName,
    SharedPreferences prefs,
  ) async {
    // Only check if browser protection is enabled globally
    final bool browserProtectionEnabled = prefs.getBool(_isBrowserProtectionKey) ?? true;
    if (!browserProtectionEnabled) return;

    // Respect global blocker and Curious Mode
    final bool isEnabled = prefs.getBool(_isBlockingEnabledKey) ?? true;
    if (!isEnabled) return;

    final int endTime = prefs.getInt(_curiousEndTimeKey) ?? 0;
    if (DateTime.now().millisecondsSinceEpoch < endTime) return;

    // Extract the URL text. Browsers fire TYPE_WINDOW_CONTENT_CHANGED events
    // when the URL bar changes. We check the event text and node content.
    final String rawText = (event.text ?? '').toLowerCase().trim();
    if (rawText.isEmpty) return;

    // Match against blocked domains
    String? blockedDomainShieldKey;
    String? matchedDomain;

    for (final entry in _domainToShieldKey.entries) {
      if (rawText.contains(entry.key)) {
        // Check if that specific shield is active
        final bool shieldActive = prefs.getBool(entry.value) ?? true;
        if (shieldActive) {
          blockedDomainShieldKey = entry.value;
          matchedDomain = entry.key;
          break;
        }
      }
    }

    if (blockedDomainShieldKey == null || matchedDomain == null) return;

    // Fire back action (closes the tab / navigates back out of the browser to home)
    if (_blockTimer == null) {
      final int delay = prefs.getInt(_blockDelaySecondsKey) ?? 0;
      final String appType = _domainFromShieldKeyToAppType(blockedDomainShieldKey);

      if (delay == 0) {
        _executeBlock(appType, prefs);
      } else {
        _blockTimer = Timer(Duration(seconds: delay), () {
          _executeBlock(appType, prefs);
          _blockTimer = null;
        });
      }
    }
  }

  String _domainFromShieldKeyToAppType(String shieldKey) {
    switch (shieldKey) {
      case 'is_youtube_shield_active':   return 'youtube';
      case 'is_instagram_shield_active': return 'instagram';
      case 'is_tiktok_shield_active':    return 'tiktok';
      case 'is_facebook_shield_active':  return 'facebook';
      case 'is_snapchat_shield_active':  return 'snapchat';
      case 'is_linkedin_shield_active':  return 'linkedin';
      default: return 'browser';
    }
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
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    return await FlutterAccessibilityService.isAccessibilityPermissionEnabled();
  }

  Future<void> openAccessibilitySettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await FlutterAccessibilityService.requestAccessibilityPermission();
  }
}
