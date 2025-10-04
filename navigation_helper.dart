import 'package:flutter/material.dart';

class NavigationHelper {
  static void goToAddGoal(BuildContext context) {
    Navigator.pushNamed(context, '/addGoal');
  }

  static void goToDashboard(BuildContext context) {
    Navigator.pushNamed(context, '/dashboard');
  }

  static void goBack(BuildContext context) {
    Navigator.pop(context);
  }
}
