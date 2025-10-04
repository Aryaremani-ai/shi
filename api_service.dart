import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:frontend/lib/config/app_config.dart';

class ApiService {
  Future<List<dynamic>> getGoals() async {
    if (AppConfig.mockMode) {
      return [
        {"id": 1, "title": "Digitize Records", "progress": 70},
        {"id": 2, "title": "Reduce File Delay", "progress": 50},
      ];
    }
    final url = Uri.parse('${AppConfig.baseUrl}/get_goals.php');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return json.decode(response.body) as List<dynamic>;
    } else {
      throw Exception('Failed to load goals');
    }
  }

  Future<bool> addGoal(Map<String, dynamic> data) async {
    if (AppConfig.mockMode) {
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }
    final url = Uri.parse('${AppConfig.baseUrl}/add_goal.php');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to add goal');
    }
  }

  Future<Map<String, dynamic>> getDashboardData() async {
    if (AppConfig.mockMode) {
      await Future.delayed(Duration(milliseconds: 300));
      return {
        "total_goals": 2,
        "completed_goals": 1,
        "average_productivity": 60.0,
        "productivity_trend": [50, 60, 70, 65, 80],
      };
    }
    final url = Uri.parse('${AppConfig.baseUrl}/get_productivity.php');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load dashboard data');
    }
  }
}
