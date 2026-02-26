import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF5C6BC0);
  static const Color primaryLight = Color(0xFF8E99F3);
  static const Color primaryDark = Color(0xFF26418F);

  static const Color secondary = Color(0xFF7E57C2);
  static const Color secondaryLight = Color(0xFFB085F5);
  static const Color secondaryDark = Color(0xFF4D2C91);

  // Backgrounds
  static const Color backgroundLight = Color(0xFFF5F6FF);
  static const Color backgroundDark = Color(0xFF0F0F1A);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1A1A2E);
  static const Color cardDark = Color(0xFF1E1E35);
  static const Color cardLight = Color(0xFFFFFFFF);

  // Status colors
  static const Color pending = Color(0xFFFFA726);
  static const Color inProgress = Color(0xFF42A5F5);
  static const Color completed = Color(0xFF66BB6A);
  static const Color overdue = Color(0xFFEF5350);

  // Neutrals
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textPrimaryDark = Color(0xFFF1F1FF);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);

  static const Color dividerLight = Color(0xFFE5E7EB);
  static const Color dividerDark = Color(0xFF2D2D4A);

  // Gradient stops
  static const List<Color> meshGradientColors = [
    Color(0xFF1A1A4E),
    Color(0xFF2D1B69),
    Color(0xFF0D0D2B),
  ];

  static const List<Color> cardGradientLight = [
    Color(0xFFFFFFFF),
    Color(0xFFF0F1FF),
  ];

  static const List<Color> cardGradientDark = [
    Color(0xFF1E1E35),
    Color(0xFF252545),
  ];
}
