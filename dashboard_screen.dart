import 'package:frontend/lib/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = false;
  String? _error;
  int totalGoals = 0;
  int completedGoals = 0;
  double averageProductivity = 0.0;
  List<double> productivityTrend = [];

  Future<void> fetchDashboardData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
  if (AppConfig.mockMode) {
      await Future.delayed(Duration(milliseconds: 500));
      setState(() {
        totalGoals = 5;
        completedGoals = 3;
        averageProductivity = 76.5;
        productivityTrend = [60, 70, 80, 90, 85];
        _loading = false;
      });
      return;
    }
    try {
      final response = await http.get(Uri.parse('http://localhost/sih_project/backend_php/api/get_productivity.php'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          totalGoals = data['total_goals'] ?? 0;
          completedGoals = data['completed_goals'] ?? 0;
          averageProductivity = (data['average_productivity'] ?? 0).toDouble();
          productivityTrend = (data['productivity_trend'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? [];
        });
      } else {
        setState(() {
          _error = 'Failed to load dashboard: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;
    return Scaffold(
      appBar: AppBar(
        title: Text('Gov Productivity Tracker'),
        backgroundColor: Colors.blue[800],
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchDashboardData,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = MediaQuery.of(context).size.width;
          final isTablet = screenWidth > 600 && screenWidth <= 1024;
          final isDesktop = screenWidth > 1024;
          final horizontalPadding = isDesktop ? 120.0 : isTablet ? 48.0 : 8.0;
          final cardPadding = isDesktop ? 32.0 : isTablet ? 24.0 : 18.0;
          return Container(
            color: Colors.blue[50],
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: horizontalPadding),
            child: _loading
                ? Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!))
                    : Column(
                        children: [
                          isDesktop
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: _buildKpiCards(),
                                )
                              : Column(
                                  children: _buildKpiCards(),
                                ),
                          SizedBox(height: 24),
                          Card(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 4,
                            child: Padding(
                              padding: EdgeInsets.all(cardPadding),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Productivity Trend', style: TextStyle(fontSize: isDesktop ? 24 : isTablet ? 20 : 18, fontWeight: FontWeight.bold, color: Colors.blue[900])),
                                  SizedBox(height: 12),
                                  SizedBox(
                                    height: isDesktop ? 300 : 200,
                                    child: productivityTrend.isEmpty
                                        ? Center(child: Text('No data'))
                                        : LineChart(
                                            LineChartData(
                                              gridData: FlGridData(show: true),
                                              borderData: FlBorderData(show: false),
                                              titlesData: FlTitlesData(
                                                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
                                                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                              ),
                                              lineBarsData: [
                                                LineChartBarData(
                                                  spots: [
                                                    for (int i = 0; i < productivityTrend.length; i++)
                                                      FlSpot(i.toDouble(), productivityTrend[i]),
                                                  ],
                                                  isCurved: true,
                                                  color: Colors.lightBlue,
                                                  barWidth: isDesktop ? 6 : 4,
                                                  dotData: FlDotData(show: false),
                                                  belowBarData: BarAreaData(show: true, color: Colors.lightBlue.withOpacity(0.2)),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
          );
        },
      ),
    );
  }

  List<Widget> _buildKpiCards() {
    return [
      _KpiCard(
        icon: Icons.flag,
        label: 'Total Goals',
        value: totalGoals.toString(),
        color: Colors.blue,
      ),
      _KpiCard(
        icon: Icons.check_circle,
        label: 'Completed Goals',
        value: completedGoals.toString(),
        color: Colors.green,
      ),
      _KpiCard(
        icon: Icons.trending_up,
        label: 'Avg. Productivity',
        value: averageProductivity.toStringAsFixed(1),
        color: Colors.orange,
      ),
    ];
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 28),
              radius: 24,
            ),
            SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                SizedBox(height: 6),
                Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
