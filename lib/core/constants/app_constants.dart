class AppConstants {
  // ============= API =============
  static const String baseUrl    = 'https://ecoplat.tn/wp-json';
  static const String apiVersion = 'v1';
  static const int connectTimeout = 30000; // ms
  static const int receiveTimeout = 30000; // ms

  // ============= API KEYS =============
  static const String tomTomApiKey = 'NSy70QKjR3Ze4pdPYPQc2GCvLYJ8M7TR';

  // ============= OSRM Routing =============
  static const String osrmUrl = 'https://router.project-osrm.org/route/v1';

  // ============= Notifications storage =============
  static const String notificationsStorageKey = 'ecoplat_notifications';
  static const String unreadCountKey          = 'ecoplat_unread_count';

  // ============= Pagination =============
  static const int defaultPageSize = 20;
  static const int maxPageSize     = 100;

  // ============= Local Storage Keys =============

  static const String tokenKey    = 'auth_token';   // JWT token
  static const String userIdKey   = 'user_id';      // kept for AppClient helper, not written by AuthLocalStorage
  static const String userTypeKey = 'user_type';    // 'customer' | 'vendor' (user space)
  static const String hasStoreKey = 'has_store';    // kept for reference, not written by AuthLocalStorage

  static const String profileCompletedKey = 'profile_completed';
  static const String themeKey            = 'theme_mode';
  static const String languageKey         = 'language';

  // ============= Auth flow =============
  /// Milliseconds to wait after a successful login before setting authResponse
  /// on the state, so Riverpod listeners have time to receive the new state
  /// before navigation fires.
  static const int postLoginDelayMs = 300;

  // ============= Image =============
  static const double maxImageSize              = 5 * 1024 * 1024; // 5 MB
  static const int    imageQuality              = 85;
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  // ============= Animation =============
  static const Duration animationDuration      = Duration(milliseconds: 300);
  static const Duration pageTransitionDuration = Duration(milliseconds: 500);

  // ============= UI =============
  static const double defaultPadding       = 16.0;
  static const double defaultBorderRadius  = 12.0;
  static const double defaultIconSize      = 24.0;
  static const double defaultButtonHeight  = 48.0;

  // ============= Map =============
  static const double defaultMapZoom  = 14.0;
  static const double defaultLatitude  = 36.8065; // Tunisia
  static const double defaultLongitude = 10.1815;

  // ============= Walking Speed =============
  static const double walkingSpeedKmPerHour = 5.0;

  // ============= Regex =============
  static const String emailRegex      = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String phoneRegex      = r'^[0-9]{8,15}$';
  static const String postalCodeRegex = r'^[0-9]{4,5}$';

  // ============= Cache Duration =============
  static const Duration cacheDuration    = Duration(hours: 24);
  static const Duration tokenExpiration  = Duration(days: 7);
}