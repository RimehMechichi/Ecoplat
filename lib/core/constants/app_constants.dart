// lib/core/constants/app_constants.dart
class AppConstants {
  // ============= API =============
  static const String baseUrl = 'https://ecoplat.tn/wp-json';
  static const String apiVersion = 'v1';
  static const int connectTimeout = 30000; // milliseconds
  static const int receiveTimeout = 30000; // milliseconds
  
  // ============= API KEYS =============
  static const String tomTomApiKey = "NSy70QKjR3Ze4pdPYPQc2GCvLYJ8M7TR";
  
  // ============= OSRM Routing =============
  static const String osrmUrl = 'https://router.project-osrm.org/route/v1';

  // ============= Storage Keys =============
  static const String notificationsStorageKey = 'ecoplat_notifications'; // Add this
  static const String unreadCountKey = 'ecoplat_unread_count'; // Add this

  // ============= Pagination =============
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // ============= Cache =============
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userTypeKey = 'user_type';
  static const String hasStoreKey = 'has_store';
  static const String profileCompletedKey = 'profile_completed';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
  
  // ============= Image =============
  static const double maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int imageQuality = 85;
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  
  // ============= Animation =============
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration pageTransitionDuration = Duration(milliseconds: 500);
  
  // ============= UI =============
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const double defaultIconSize = 24.0;
  static const double defaultButtonHeight = 48.0;
  
  // ============= Map =============
  static const double defaultMapZoom = 14.0;
  static const double defaultLatitude = 36.8065; // Tunisia
  static const double defaultLongitude = 10.1815;
  
  // ============= Walking Speed =============
  static const double walkingSpeedKmPerHour = 5.0; // Average walking speed
  
  // ============= Regex =============
  static const String emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String phoneRegex = r'^[0-9]{8,15}$';
  static const String postalCodeRegex = r'^[0-9]{4,5}$';
  
  // ============= Cache Duration =============
  static const Duration cacheDuration = Duration(hours: 24);
  static const Duration tokenExpiration = Duration(days: 7);
}