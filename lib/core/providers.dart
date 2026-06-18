import 'package:ecoplat/features/customer_features/orders/state/order_state.dart';
import 'package:ecoplat/features/profile/controller/manage_profile.dart';
import 'package:ecoplat/features/profile/state/manage_profile.dart';
import 'package:ecoplat/services/auth_service.dart';
import 'package:ecoplat/services/order_service.dart';
import 'package:ecoplat/services/products_service.dart';
import 'package:ecoplat/services/stores_service.dart';
import 'package:ecoplat/services/categories_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../features/customer_features/stores/controllres/store_profile_controller.dart';
import '../features/auth/controller/sign_in_controller.dart';
import '../features/auth/controller/sign_up_controller.dart';
import '../features/auth/state/profile_store_state.dart';
import '../features/customer_features/addToOrder/controller/cart_controller.dart';
import '../features/customer_features/addToOrder/state/cart_state.dart';
import '../services/users_service.dart';
import '../features/auth/controller/user_profile_controller.dart';
import '../features/auth/state/user_profile_state.dart';

import '../features/customer_features/home/state/store_state.dart';
import '../features/customer_features/filter_and_search/controller/search_products_controller.dart';
import '../features/customer_features/filter_and_search/state/search_state.dart';
import '../features/customer_features/home/controller/stores_controller.dart';
import '../features/customer_features/orders/controller/orders_controller.dart';
import '../features/customer_features/storedetails/controller/product_controller.dart';
import '../features/customer_features/storedetails/controller/products_store_controller.dart';
import '../features/customer_features/storedetails/state/product_state.dart';
import '../features/store_features/orders/reposetory/orders_repo.dart';
import '../features/store_features/orders/controllers/orders_controller.dart';
import '../features/store_features/orders/state/orders_state.dart';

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
  return OrdersService(apiUrl: _defaultAPIUrlWP);  // Changed baseUrl to apiUrl
});

final categoryServiceProvider = Provider<CategoryService>(
  (ref) => CategoryService(),
);

final signUpControllerProvider =
    StateNotifierProvider<SignUpController, SignUpState>((ref) {
      final authService = ref.read(authServiceProvider);
      return SignUpController(authService);
    });

final signInControllerProvider =
    StateNotifierProvider<SignInController, SignInState>((ref) {
      final authService = ref.read(authServiceProvider);
      return SignInController(authService, ref);
    });

final userProfileControllerProvider =
    StateNotifierProvider.autoDispose<UserProfileController, UserProfileState>((
      ref,
    ) {
      final userService = ref.watch(userServiceProvider);
      return UserProfileController(userService);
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
      return ProductController(productService);
    });

final ordersControllerProvider =
    StateNotifierProvider<OrdersController, OrdersState>((ref) {
      final orderService = ref.read(orderServiceProvider);
      return OrdersController(orderService, ref);
    });

/// Provider global
final searchProductsControllerProvider =
    StateNotifierProvider<SearchProductsController, SearchProductsState>((ref) {
      final productService = ref.read(productServiceProvider);
      return SearchProductsController(productService);
    });

final productsStoreControllerProvider = StateNotifierProvider.autoDispose
    .family<ProductsStoreController, ProductState, int>((ref, storeId) {
      final productService = ref.read(productServiceProvider);
      return ProductsStoreController(productService, storeId);
    });

final cartControllerProvider = StateNotifierProvider<CartController, CartState>(
  (ref) {
    return CartController();
  },
);

// Provider pour le total des articles
final cartTotalItemsProvider = Provider<int>((ref) {
  return ref.watch(cartControllerProvider).totalItems;
});

// Provider pour le montant total
final cartTotalAmountProvider = Provider<double>((ref) {
  return ref.watch(cartControllerProvider).totalAmount;
});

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
      return VendorOrdersController(repository);
    });

final manageProfileControllerProvider =
    StateNotifierProvider<ManageProfileController, ManageProfileState>(
      (ref) => ManageProfileController(ref),
    );

  // ══════════════════════════════════
  // GLOBAL LOADING
  // ══════════════════════════════════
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