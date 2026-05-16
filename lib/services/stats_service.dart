import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class StatsService {
  static const String _dailyPrefix = 'daily_blocked_';
  static const String _totalKey = 'shorts_blocked_count';

  static Future<void> incrementBlockedCount(String appType) async {
    final prefs = await SharedPreferences.getInstance();
    final dateStr = _getDateString(DateTime.now());
    
    // Increment specific app count for today
    final appDayKey = 'daily_${appType}_$dateStr';
    int appCount = prefs.getInt(appDayKey) ?? 0;
    await prefs.setInt(appDayKey, appCount + 1);

    // Increment global today count
    final todayKey = '$_dailyPrefix$dateStr';
    int todayCount = prefs.getInt(todayKey) ?? 0;
    await prefs.setInt(todayKey, todayCount + 1);

    // Increment total global count
    int totalCount = prefs.getInt(_totalKey) ?? 0;
    await prefs.setInt(_totalKey, totalCount + 1);
  }

  static Future<Map<int, double>> getLast7DaysStats() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<int, double> stats = {};
    
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
        final day = now.subtract(Duration(days: i));
        final dateStr = _getDateString(day);
        final key = '$_dailyPrefix$dateStr';
        final count = prefs.getInt(key) ?? 0;
        
        stats[6 - i] = count.toDouble();
    }
    
    return stats;
  }

  static Future<List<Map<String, double>>> getWeeklyBreakdown() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, double>> bkdwn = [];
    final apps = ['youtube', 'instagram', 'facebook', 'tiktok', 'snapchat', 'linkedin'];
    
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
        final day = now.subtract(Duration(days: i));
        final dateStr = _getDateString(day);
        final Map<String, double> dayData = {};
        
        for (var app in apps) {
          final key = 'daily_${app}_$dateStr';
          dayData[app] = (prefs.getInt(key) ?? 0).toDouble();
        }
        bkdwn.add(dayData);
    }
    
    return bkdwn;
  }

  static String _getDateString(DateTime date) {
    return DateFormat('yyyy_MM_dd').format(date);
  }
}
