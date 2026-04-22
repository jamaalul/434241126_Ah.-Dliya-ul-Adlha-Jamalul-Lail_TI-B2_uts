import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF4F46E5);       // indigo-600
  static const Color primaryLight = Color(0xFF818CF8);  // indigo-400
  static const Color primaryDark = Color(0xFF3730A3);   // indigo-800
  static const Color secondary = Color(0xFF06B6D4);     // cyan-500
  static const Color accent = Color(0xFFF59E0B);        // amber-500

  // Status
  static const Color statusOpen = Color(0xFF3B82F6);      // blue-500
  static const Color statusInProgress = Color(0xFFF97316); // orange-500
  static const Color statusResolved = Color(0xFF22C55E);   // green-500
  static const Color statusClosed = Color(0xFF9CA3AF);     // gray-400

  // Priority
  static const Color priorityLow = Color(0xFF22C55E);     // green-500
  static const Color priorityMedium = Color(0xFFF59E0B);  // amber-500
  static const Color priorityHigh = Color(0xFFEF4444);    // red-500

  // Neutral
  static const Color surface = Color(0xFFF8FAFC);
  static const Color surfaceDark = Color(0xFF1E1B4B);
  static const Color cardDark = Color(0xFF2D2A5E);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);
}
