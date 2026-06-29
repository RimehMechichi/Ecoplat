import 'package:flutter/material.dart';

// Import all your screens
import '../../features/Welcome_main/welcome_screen.dart';
import '../../features/auth/views/sign_in_screen.dart';
import '../../features/auth/views/sign_up_screen.dart';
import '../../features/auth/views/sign_up_store.dart';
import '../../features/store_features/profile/views/complete_store_profile.dart';
import '../../features/store_features/tab_navigator.dart';
import '../../features/customer_features/orders/views/orders_screen.dart';
import '../../features/customer_features/home/views/home_screen.dart';
import '../../features/profile/views/user_profile/profile_screen.dart';
//import '../../features/customer_features/cart/views/cart_screen.dart';
//import '../../features/customer_features/favorites/views/favorites_screen.dart';
//import '../../features/customer_features/settings/views/settings_screen.dart';
import 'package:ecoplat/features/notifications/views/notifications_screen.dart';

class AppRoutes {
  // Route names
  //static const String welcome = '/';
  static const String main = '/main';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String signUpStore = '/sign-up-store';
  static const String completeProfile = '/complete-profile';
  static const String storeHome = '/store-home';
  static const String home = '/home';
  static const String orders = '/orders';
  static const String profile = '/profile';
  static const String cart = '/cart';
  static const String notifications = '/notifications';
  // static const String settings = '/settings';
  static const String orderDetails = '/order-details';
  static const String productDetails = '/product-details';
  static const String storeDetails = '/store-details';
  static const String dashboard = '/store-dashboard';
  static const String products = '/store-products';
  static const String addProduct = '/store-add-product';
  static const String editProduct = '/store-edit-product';
  static const String profileEdit = '/store-profile-edit';

  // Routes map
  static Map<String, WidgetBuilder> get routes => {
    //welcome: (context) => const WelcomeScreen(),
    signIn: (context) => const SignInScreen(),
    signUp: (context) => const SignUpScreen(),
    signUpStore: (context) => const SignUpStore(),
    completeProfile: (context) => const CompleteStoreProfile(),
    storeHome: (context) => const TabNavigatorStore(),
    home: (context) => const HomeScreen(),
    orders: (context) => const OrdersScreen(),
    profile: (context) => const ProfileScreen(),
    notifications: (context) => const NotificationsScreen(), // Added this line
    //cart: (context) => const CartScreen(),
    //favorites: (context) => const FavoritesScreen(),
    //settings: (context) => const SettingsScreen(),
  };

  // Navigation methods
  static void navigateTo(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushNamed(context, routeName, arguments: arguments);
  }

  static void navigateToReplacement(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushReplacementNamed(context, routeName, arguments: arguments);
  }

  static void navigateToAndRemoveUntil(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  static void navigateToAndClearStack(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      routeName,
      (Route<dynamic> route) => false,
      arguments: arguments,
    );
  }

  static void pop(BuildContext context, {Object? result}) {
    Navigator.pop(context, result);
  }

  static void popUntil(BuildContext context, String routeName) {
    Navigator.popUntil(context, ModalRoute.withName(routeName));
  }

  static bool canPop(BuildContext context) {
    return Navigator.canPop(context);
  }
}

// ============= ROUTE EXTENSIONS =============

extension NavigationExtension on BuildContext {
  void push(String routeName, {Object? arguments}) {
    Navigator.pushNamed(this, routeName, arguments: arguments);
  }

  void pushReplacement(String routeName, {Object? arguments}) {
    Navigator.pushReplacementNamed(this, routeName, arguments: arguments);
  }

  void pushAndRemoveUntil(String routeName, {Object? arguments}) {
    Navigator.pushNamedAndRemoveUntil(
      this,
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  void pop({Object? result}) {
    Navigator.pop(this, result);
  }

  void popUntil(String routeName) {
    Navigator.popUntil(this, ModalRoute.withName(routeName));
  }

  bool get canPop => Navigator.canPop(this);
}

// ============= NAVIGATION WITH RIVERPROD =============

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;
  NavigationService._internal();

  GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<dynamic> navigateTo(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamed(
      routeName,
      arguments: arguments,
    );
  }

  Future<dynamic> navigateToReplacement(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushReplacementNamed(
      routeName,
      arguments: arguments,
    );
  }

  Future<dynamic> navigateToAndRemoveUntil(
    String routeName, {
    Object? arguments,
  }) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  void pop({Object? result}) {
    navigatorKey.currentState!.pop(result);
  }

  bool canPop() {
    return navigatorKey.currentState!.canPop();
  }

  void popUntil(String routeName) {
    navigatorKey.currentState!.popUntil(ModalRoute.withName(routeName));
  }
}
