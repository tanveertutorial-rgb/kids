import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/stats_service.dart';

class FocusChart extends StatelessWidget {
  const FocusChart({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, double>>>(
      future: StatsService.getWeeklyBreakdown(),
      builder: (context, snapshot) {
        final List<Map<String, double>> data = snapshot.data ?? List.generate(7, (_) => {});

        return Column(
          children: [
            AspectRatio(
              aspectRatio: 1.7,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _getMaxY(data),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final labels = _getDayLabels();
                          final index = value.toInt();
                          if (index < 0 || index >= labels.length) return const SizedBox.shrink();
                          
                          return Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Text(
                              labels[index],
                              style: TextStyle(
                                color: const Color(0xFF777777),
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(7, (index) => _makeGroupData(index, data[index])),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            _buildLegend(),
          ],
        );
      },
    );
  }

  double _getMaxY(List<Map<String, double>> data) {
    double max = 0;
    for (var day in data) {
      double dayTotal = 0;
      day.forEach((_, v) => dayTotal += v);
      if (dayTotal > max) max = dayTotal;
    }
    return max < 10 ? 10 : max + 5;
  }

  List<String> _getDayLabels() {
    final now = DateTime.now();
    final List<String> weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final List<String> labels = [];
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      labels.add(weekdays[day.weekday - 1]);
    }
    return labels;
  }

  BarChartGroupData _makeGroupData(int x, Map<String, double> dayData) {
    final double youtubeCount = dayData['youtube'] ?? 0;
    final double instagramCount = dayData['instagram'] ?? 0;
    final double facebookCount = dayData['facebook'] ?? 0;
    final double total = youtubeCount + instagramCount + facebookCount;

    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: total == 0 ? 0.1 : total, // Small hint for 0 state
          width: 14.w,
          borderRadius: BorderRadius.circular(4.r),
          color: Colors.transparent, // We use stack items
          rodStackItems: [
            BarChartRodStackItem(0, youtubeCount, const Color(0xFFFF0000)),
            BarChartRodStackItem(youtubeCount, youtubeCount + instagramCount, const Color(0xFFE1306C)),
            BarChartRodStackItem(youtubeCount + instagramCount, youtubeCount + instagramCount + facebookCount, const Color(0xFF1877F2)),
          ],
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 20,
            color: Colors.black.withOpacity(0.04),
          ),
        ),
      ],
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem('YT', const Color(0xFFFF0000)),
        SizedBox(width: 16.w),
        _legendItem('IG', const Color(0xFFE1306C)),
        SizedBox(width: 16.w),
        _legendItem('FB', const Color(0xFF1877F2)),
      ],
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8.r,
          height: 8.r,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(color: const Color(0xFF777777), fontSize: 10.sp, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
