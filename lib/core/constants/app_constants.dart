// lib/core/constants/app_constants.dart
class AppConstants {
  // ============= API =============
  static const String baseUrl = 'https://ecoplat.tn/wp-json';
  static const String apiVersion = 'v1';
  static const int connectTimeout = 30000; // ms
  static const int receiveTimeout = 30000; // ms

  // ============= API ENDPOINTS =============
  static const String apiBase = '$baseUrl/$apiVersion';

  // Auth endpoints
  static const String authLogin = '/jwt-auth/v1/token';
  static const String authRegister = '/mobile/v1/register';
  static const String authRegisterVendor = '/mobile/v1/vendor/register';
  static const String authSocialLoginGoogle = '/v1/google-login';
  static const String authSocialLoginApple = '/v1/apple-login';
  static const String authRefresh = '/wp/v2/users/me';
  static const String authLogout = '/custom/v1/logout';
  static const String authDeleteAccount = '/custom/v1/delete-account';

  // User endpoints
  static const String userProfile = '/wp/v2/users/me';
  static const String userUpdate = '/wp/v2/users/me';

  // Store endpoints
  static const String storeBase = '/dokan/v1/stores';
  static const String storeById = '/dokan/v1/stores';
  static const String storeProfile = '/dokan/v1/stores/me';
  static const String storeUpdate = '/dokan/v1/stores/me';
  static const String storesNearby = '/dokan/v1/stores/nearby';
  static const String storesSearch = '/dokan/v1/stores/search';

  // Product endpoints
  static const String productBase = '/wc/v3/products';
  static const String products = '/wc/v3/products';
  static const String productById = '/wc/v3/products';
  static const String productCreate = '/wc/v3/products';
  static const String productUpdate = '/wc/v3/products';
  static const String productDelete = '/wc/v3/products';
  static const String productCategories = '/wc/v3/products/categories';
  static const String productFeatured = '/wc/v3/products?featured=true';
  static const String productVendor = '/dokan/v1/products';

  // Order endpoints
  static const String orderBase = '/wc/v3/orders';
  static const String orders = '/wc/v3/orders';
  static const String orderById = '/wc/v3/orders';
  static const String orderCreate = '/wc/v3/orders';
  static const String orderUpdate = '/wc/v3/orders';
  static const String orderStatus = '/wc/v3/orders';
  static const String orderCustomer = '/wc/v3/orders?customer=';

  // ============= API KEYS =============
  static const String tomTomApiKey = 'NSy70QKjR3Ze4pdPYPQc2GCvLYJ8M7TR';

  // ============= OSRM Routing =============
  static const String osrmUrl = 'https://router.project-osrm.org/route/v1';

  // ============= Notifications storage =============
  static const String notificationsStorageKey = 'ecoplat_notifications';
  static const String unreadCountKey = 'ecoplat_unread_count';

  // ============= Pagination =============
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // ============= Local Storage Keys =============
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userTypeKey = 'user_type';
  static const String hasStoreKey = 'has_store';
  static const String profileCompletedKey = 'profile_completed';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  // ============= Auth flow =============
  static const int postLoginDelayMs = 300;

  // ============= Image =============
  static const double maxImageSize = 5 * 1024 * 1024; // 5 MB
  static const int imageQuality = 85;
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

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
  static const double walkingSpeedKmPerHour = 5.0;

  // ============= Regex =============
  static const String emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String phoneRegex = r'^[0-9]{8,15}$';
  static const String postalCodeRegex = r'^[0-9]{4,5}$';

  // ============= Cache Duration =============
  static const Duration cacheDuration = Duration(hours: 24);
  static const Duration tokenExpiration = Duration(days: 7);
}
