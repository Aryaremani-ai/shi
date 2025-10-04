import 'package:frontend/lib/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class AddGoalScreen extends StatefulWidget {
  @override
  _AddGoalScreenState createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _targetValueController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  bool _loading = false;

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd-MM-yyyy').format(date);
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initialDate = isStart ? (_startDate ?? now) : (_endDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submitGoal() async {
    if (!_formKey.currentState!.validate() || _startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields and select dates.')),
      );
      return;
    }
    setState(() { _loading = true; });
    final goalData = {
      'title': _titleController.text,
      'description': _descriptionController.text,
      'targetValue': _targetValueController.text,
      'startDate': DateFormat('dd-MM-yyyy').format(_startDate!),
      'endDate': DateFormat('dd-MM-yyyy').format(_endDate!),
    };
  if (AppConfig.mockMode) {
      await Future.delayed(Duration(milliseconds: 500));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mock goal added successfully!')),
      );
      setState(() { _loading = false; });
      Navigator.pop(context);
      return;
    }
    try {
      final response = await http.post(
        Uri.parse('http://localhost/sih_project/backend_php/api/add_goal.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(goalData),
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Goal added successfully!')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add goal: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gov Productivity Tracker'),
        backgroundColor: Colors.blue[800],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = MediaQuery.of(context).size.width;
          final isTablet = screenWidth > 600 && screenWidth <= 1024;
          final isDesktop = screenWidth > 1024;
          final horizontalPadding = isDesktop ? 120.0 : isTablet ? 48.0 : 24.0;
          return Container(
            color: Colors.blue[50],
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(labelText: 'Title', filled: true, fillColor: Colors.white),
                      validator: (v) => v == null || v.isEmpty ? 'Enter title' : null,
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(labelText: 'Description', filled: true, fillColor: Colors.white),
                      validator: (v) => v == null || v.isEmpty ? 'Enter description' : null,
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _targetValueController,
                      decoration: InputDecoration(labelText: 'Target Value', filled: true, fillColor: Colors.white),
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.isEmpty ? 'Enter target value' : null,
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(_startDate == null
                              ? 'Start Date: Not selected'
                              : 'Start Date: ${_formatDate(_startDate)}',
                              style: TextStyle(color: Colors.blue[900])),
                        ),
                        TextButton(
                          onPressed: () => _pickDate(isStart: true),
                          child: Text('Select', style: TextStyle(color: Colors.blue[700])),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(_endDate == null
                              ? 'End Date: Not selected'
                              : 'End Date: ${_formatDate(_endDate)}',
                              style: TextStyle(color: Colors.blue[900])),
                        ),
                        TextButton(
                          onPressed: () => _pickDate(isStart: false),
                          child: Text('Select', style: TextStyle(color: Colors.blue[700])),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _loading ? null : _submitGoal,
                      child: _loading
                          ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text('Submit'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
