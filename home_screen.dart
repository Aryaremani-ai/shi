import 'package:frontend/lib/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _goals = [];
  bool _loading = false;
  String? _error;

  Future<void> fetchGoals() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    if (mockMode) {
      await Future.delayed(Duration(milliseconds: 500));
      setState(() {
        _goals = [
          {'title': 'Mock Goal 1', 'progress': 40},
          {'title': 'Mock Goal 2', 'progress': 80},
        ];
        _loading = false;
      });
      return;
    }
    try {
      final response = await http.get(Uri.parse('http://localhost/sih_project/backend_php/api/get_goals.php'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _goals = data is List ? data : [];
        });
      } else {
        setState(() {
          _error = 'Failed to load goals: ${response.statusCode}';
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
    fetchGoals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gov Productivity Tracker'),
        backgroundColor: Colors.blue[800],
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchGoals,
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
                    : _goals.isEmpty
                        ? Center(child: Text('No goals found.'))
                        : ListView.builder(
                            itemCount: _goals.length,
                            itemBuilder: (context, index) {
                              final goal = _goals[index];
                              final title = goal['title'] ?? 'Untitled';
                              final progress = goal['progress'] ?? 0;
                              return Container(
                                margin: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.08),
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(cardPadding),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: TextStyle(
                                          fontSize: isDesktop ? 24 : isTablet ? 20 : 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue[900],
                                        ),
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'Progress: ${progress}%',
                                        style: TextStyle(
                                          fontSize: isDesktop ? 18 : 14,
                                          color: Colors.blueGrey,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      _GradientProgressBar(
                                        value: (progress is num ? progress.toDouble() : 0) / 100,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          );
        },
      ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue[700],
        onPressed: () {
          Navigator.pushNamed(context, '/addGoal');
        },
        child: Icon(Icons.add),
        tooltip: 'Add Goal',
      ),
    );
  }
}

class _GradientProgressBar extends StatelessWidget {
  final double value; // 0.0 to 1.0
  const _GradientProgressBar({Key? key, required this.value}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 16,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[200],
      ),
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                width: constraints.maxWidth * value.clamp(0.0, 1.0),
                height: 16,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: [
                      Colors.blueAccent,
                      Colors.lightBlueAccent,
                      Colors.greenAccent,
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
