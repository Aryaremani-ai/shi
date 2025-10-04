import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ProgressChart extends StatelessWidget {
  final List<Map<String, dynamic>> progressData;
  final double height;

  const ProgressChart({
    Key? key,
    required this.progressData,
    this.height = 220,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (progressData.isEmpty) {
      return Center(child: Text('No progress data'));
    }
    // Prepare data for chart
    final spots = <FlSpot>[];
    final xLabels = <String>[];
    for (int i = 0; i < progressData.length; i++) {
      final item = progressData[i];
      spots.add(FlSpot(i.toDouble(), (item['value'] as num).toDouble()));
      xLabels.add(item['date'].toString());
    }
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: 0,
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int idx = value.toInt();
                  if (idx >= 0 && idx < xLabels.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(xLabels[idx], style: TextStyle(fontSize: 10)),
                    );
                  }
                  return Container();
                },
                interval: 1,
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.lightBlue,
              barWidth: 4,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: Colors.lightBlue.withOpacity(0.18)),
              isStrokeCapRound: true,
              curveSmoothness: 0.3,
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              tooltipBgColor: Colors.white,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  int idx = spot.x.toInt();
                  return LineTooltipItem(
                    '${xLabels[idx]}\nValue: ${spot.y.toStringAsFixed(1)}',
                    TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  );
                }).toList();
              },
            ),
            handleBuiltInTouches: true,
          ),
        ),
        swapAnimationDuration: Duration(milliseconds: 600),
        swapAnimationCurve: Curves.easeInOut,
      ),
    );
  }
}
