// lib/core/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF17652F);  // Updated to match constants
  static const Color primaryLight = Color(0xFF60AD5E);
  static const Color primaryDark = Color(0xFF005005);
  
  // Secondary/Accent colors
  static const Color secondary = Color(0xFFFFA000);
  static const Color secondaryLight = Color(0xFFFFD045);
  static const Color secondaryDark = Color(0xFFC67100);
  static const Color accent = Color(0xFFB2CE90);  // From constants
  
  // Neutral colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  
  // Text colors
  static const Color textPrimary = Color(0xFF010F07);  // titleColor from constants
  static const Color textSecondary = Color(0xFF868686);  // bodyTextColor from constants
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textDisabled = Color(0xFF9E9E9E);
  static const Color textBody = Color(0xFF868686);  // bodyTextColor from constants
  
  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
  static const Color orangeStatus = Color(0xFFF2CC8F);  // From constants
  static const Color redStatus = Color(0xFFBC4749);  // From constants
  
  // Border colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderFocus = Color(0xFF17652F);
  static const Color borderError = Color(0xFFE53935);
  
  // Additional colors
  static const Color divider = Color(0xFFEEEEEE);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);
  static const Color grey = Color(0xFFE5E5E5);  // From constants
  static const Color input = Color(0xFFF5F5EF);  // From constants
  
  // Social colors
  static const Color google = Color(0xFFDB4437);
  static const Color apple = Color(0xFF000000);
  static const Color facebook = Color(0xFF4267B2);
  
  // Gradient colors
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, secondaryDark],
  );
}

// Keep legacy constants for backward compatibility
// Remove these after migrating all files
const Color titleColor = AppColors.textPrimary;
const Color primaryColor = AppColors.primary;
const Color accentColor = AppColors.accent;
const Color bodyTextColor = AppColors.textBody;
const Color greyColor = AppColors.grey;
const Color inputColor = AppColors.input;
const Color orangeStatus = AppColors.orangeStatus;
const Color redStatus = AppColors.redStatus;