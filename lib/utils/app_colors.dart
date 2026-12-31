import 'package:flutter/material.dart';

/// Centralized Material 3 color palette and styling constants.
class AppColors {
  AppColors._();

  // Brand colors
  static const Color primary = Color(0xFF3949AB); // Indigo 600
  static const Color primaryDark = Color(0xFF283593);
  static const Color secondary = Color(0xFF00897B); // Teal 600

  // Neutral surfaces
  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1A1D29);
  static const Color textSecondary = Color(0xFF5F667A);
  static const Color border = Color(0xFFE0E3EB);

  // Priority badge colors
  static const Color priorityHighBg = Color(0xFFFDECEC);
  static const Color priorityHighText = Color(0xFFC62828);

  static const Color priorityMediumBg = Color(0xFFFFF4E5);
  static const Color priorityMediumText = Color(0xFFEF6C00);

  static const Color priorityLowBg = Color(0xFFE8F5E9);
  static const Color priorityLowText = Color(0xFF2E7D32);

  // Status colors
  static const Color statusPendingBg = Color(0xFFE8EAF6);
  static const Color statusPendingText = Color(0xFF3949AB);

  static const Color statusCompletedBg = Color(0xFFE0F2F1);
  static const Color statusCompletedText = Color(0xFF00695C);

  // Semantic feedback
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2E7D32);

  static Color priorityBackground(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return priorityHighBg;
      case 'medium':
        return priorityMediumBg;
      case 'low':
      default:
        return priorityLowBg;
    }
  }

  static Color priorityForeground(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return priorityHighText;
      case 'medium':
        return priorityMediumText;
      case 'low':
      default:
        return priorityLowText;
    }
  }
}
