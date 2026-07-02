import 'package:ecoplat/features/customer_features/orders/state/order_state.dart';
import 'package:ecoplat/features/profile/controller/manage_profile.dart';
import 'package:ecoplat/features/profile/state/manage_profile.dart';
import 'package:ecoplat/services/auth_service.dart';
import 'package:ecoplat/services/order_service.dart';
import 'package:ecoplat/services/payment_service.dart';
import 'package:ecoplat/services/products_service.dart';
import 'package:ecoplat/services/stores_service.dart';
import 'package:ecoplat/services/categories_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

// Import your auth-related files
import '../../features/auth/state/sign_in_state.dart';
import '../../features/auth/controller/sign_in_controller.dart';
import '../../features/auth/controller/sign_up_controller.dart';
//import '../../features/auth/state/sign_in_state.dart';

import '../../features/customer_features/stores/controllres/store_profile_controller.dart';
import '../../features/customer_features/stores/state/profile_store_state.dart';
import '../../features/customer_features/addToOrder/controller/cart_controller.dart';
import '../../features/customer_features/addToOrder/state/cart_state.dart';
import '../../services/users_service.dart';
import '../../features/profile/controller/user_profile_controller.dart';
import '../../features/profile/state/user_profile_state.dart';
import '../../features/customer_features/stores/state/store_state.dart';
import '../../features/customer_features/filter_and_search/controller/search_products_controller.dart';
import '../../features/customer_features/filter_and_search/state/search_state.dart';
import '../../features/customer_features/stores/controllres/stores_controller.dart';
import '../../features/customer_features/orders/controller/orders_controller.dart';
import '../../features/customer_features/products/controller/product_controller.dart';
import '../../features/customer_features/products/controller/products_store_controller.dart';
import '../../features/customer_features/products/state/product_state.dart';
import '../../features/store_features/orders/repository/orders_repo.dart';
import '../../features/store_features/orders/controllers/vendor_orders_controller.dart';
import '../../features/store_features/orders/state/orders_state.dart';
import '../../features/notifications/models/notification_model.dart';
import '../../features/notifications/states/notifications_state.dart';
import '../../services/notification_service.dart';
import '../notifications_notifier.dart';
import '../services/localization_service.dart';

var _defaultAPIUrlDokan = dotenv.env['API_URL_DOKAN'];
var _defaultAPIUrlWP = dotenv.env['API_URL_WP'];

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(apiUrl: _defaultAPIUrlWP),
);

final storeServiceProvider = Provider<StoreService>(
  (ref) => StoreService(apiUrl: _defaultAPIUrlDokan),
);

final productServiceProvider = Provider<ProductService>(
  (ref) => ProductService(apiUrl: _defaultAPIUrlWP),
);

final userServiceProvider = Provider<UserService>(
  (ref) => UserService(apiUrl: _defaultAPIUrlWP),
);

final orderServiceProvider = Provider<OrdersService>((ref) {
  return OrdersService(apiUrl: _defaultAPIUrlWP);
});

final paymentServiceProvider = Provider<PaymentService>((ref) {
  return PaymentService();
});

final categoryServiceProvider = Provider<CategoryService>(
  (ref) => CategoryService(),
);

class LocaleController extends StateNotifier<Locale> {
  LocaleController() : super(LocalizationService.defaultLocale) {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    state = await LocalizationService.loadLocale();
  }

  Future<void> setLocale(Locale locale) async {
    final normalizedLocale = LocalizationService.normalize(locale);
    state = normalizedLocale;
    await LocalizationService.saveLocale(normalizedLocale);
  }
}

final localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale>(
      (ref) => LocaleController(),
    );

// ═══════════════════════════════════════════════════════════════════
// AUTH PROVIDERS
// ═══════════════════════════════════════════════════════════════════

final signUpControllerProvider =
    StateNotifierProvider<SignUpController, SignUpState>((ref) {
      final authService = ref.read(authServiceProvider);
      return SignUpController(authService);
    });

// ✅ FIXED: Properly reference SignInState
final signInControllerProvider =
    StateNotifierProvider<SignInController, SignInState>((ref) {
      final authService = ref.read(authServiceProvider);
      return SignInController(authService, ref);
    });

// ═══════════════════════════════════════════════════════════════════
// PROFILE PROVIDERS
// ═══════════════════════════════════════════════════════════════════

// In your providers.dart
final userProfileControllerProvider =
    StateNotifierProvider<UserProfileController, UserProfileState>((ref) {
      final userService = ref.watch(userServiceProvider);
      final authService = ref.watch(authServiceProvider);
      return UserProfileController(userService, authService);
    });

final storeProfileControllerProvider =
    StateNotifierProvider.autoDispose<
      StoreProfileController,
      StoreProfileState
    >((ref) {
      final storeService = ref.watch(storeServiceProvider);
      return StoreProfileController(storeService);
    });

final storeControllerProvider =
    StateNotifierProvider<StoreController, StoreState>((ref) {
      final storeService = ref.read(storeServiceProvider);
      return StoreController(storeService);
    });

final productControllerProvider =
    StateNotifierProvider<ProductController, ProductState>((ref) {
      final productService = ref.read(productServiceProvider);
      return ProductController(productService, ref);
    });

final ordersControllerProvider =
    StateNotifierProvider<OrdersController, OrdersState>((ref) {
      final orderService = ref.read(orderServiceProvider);
      return OrdersController(orderService, ref);
    });

final searchProductsControllerProvider =
    StateNotifierProvider<SearchProductsController, SearchProductsState>((ref) {
      final productService = ref.read(productServiceProvider);
      return SearchProductsController(productService);
    });

final productsStoreControllerProvider = StateNotifierProvider.autoDispose
    .family<ProductsStoreController, ProductState, int>((ref, storeId) {
      final productService = ref.read(productServiceProvider);
      return ProductsStoreController(productService, storeId, ref);
    });

// ═══════════════════════════════════════════════════════════════════
// CART PROVIDERS
// ═══════════════════════════════════════════════════════════════════

final cartControllerProvider = StateNotifierProvider<CartController, CartState>(
  (ref) {
    return CartController();
  },
);

final cartTotalItemsProvider = Provider<int>((ref) {
  return ref.watch(cartControllerProvider).totalItems;
});

final cartTotalAmountProvider = Provider<double>((ref) {
  return ref.watch(cartControllerProvider).totalAmount;
});

// ═══════════════════════════════════════════════════════════════════
// STORE & VENDOR PROVIDERS
// ═══════════════════════════════════════════════════════════════════

final profileCompletedProvider = StateProvider<bool>((ref) => false);

final vendorOrdersRepositoryProvider = Provider<VendorOrdersRepository>((ref) {
  return VendorOrdersRepository();
});

final vendorOrdersControllerProvider =
    StateNotifierProvider.autoDispose<
      VendorOrdersController,
      VendorOrdersState
    >((ref) {
      final repository = ref.watch(vendorOrdersRepositoryProvider);
      return VendorOrdersController(repository, ref);
    });

final manageProfileControllerProvider =
    StateNotifierProvider<ManageProfileController, ManageProfileState>(
      (ref) => ManageProfileController(ref),
    );

// ═══════════════════════════════════════════════════════════════════
// GLOBAL LOADING
// ═══════════════════════════════════════════════════════════════════

class GlobalLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void show({String? message}) => state = true;
  void hide() => state = false;
}

final globalLoadingControllerProvider =
    NotifierProvider<GlobalLoadingNotifier, bool>(
      () => GlobalLoadingNotifier(),
    );

// ═══════════════════════════════════════════════════════════════════
// NOTIFICATIONS
// ═══════════════════════════════════════════════════════════════════

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, NotificationsState>(
      (ref) => NotificationsNotifier(ref.read(notificationServiceProvider)),
    );

final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).unreadCount;
});

final filteredNotificationsProvider = Provider<List<NotificationModel>>((ref) {
  return ref.watch(notificationsProvider).filteredNotifications;
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref, apiUrl: _defaultAPIUrlWP);
});
