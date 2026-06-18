// lib/core/utils/responsive_utils.dart
import 'package:flutter/material.dart';

class ResponsiveUtils {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;
  
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;
  
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;
  
  static double getWidth(BuildContext context, {double percentage = 1}) {
    return MediaQuery.of(context).size.width * percentage;
  }
  
  static double getHeight(BuildContext context, {double percentage = 1}) {
    return MediaQuery.of(context).size.height * percentage;
  }
  
  static double getResponsiveFontSize(BuildContext context, double size) {
    double scaleFactor = getWidth(context, percentage: 1) / 375; // 375 is iPhone SE width
    return size * scaleFactor.clamp(0.8, 1.2);
  }
  
  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.all(16);
    } else if (isTablet(context)) {
      return const EdgeInsets.all(24);
    } else {
      return const EdgeInsets.all(32);
    }
  }
  
  static double getResponsiveImageSize(BuildContext context, {double mobile = 100, double tablet = 150, double desktop = 200}) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }
}