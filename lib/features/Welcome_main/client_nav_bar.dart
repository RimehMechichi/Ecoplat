import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ecoplat/core/core.dart';

import 'package:ecoplat/features/auth/views/sign_in_screen.dart';
import 'package:ecoplat/features/customer_features/orders/views/orders_screen.dart';
import 'package:ecoplat/features/profile/views/user_profile/profile_screen.dart';
//import 'package:ecoplat/features/customer_features/filter_and_search/views/search_screen.dart';
import 'package:ecoplat/features/customer_features/home/views/home_screen.dart';
import 'package:ecoplat/features/customer_features/orderDetails/views/order_details_screen.dart';
import '../localisation/views/nearby_stores_map_screen.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navIndexProvider);
    final state = ref.watch(signInControllerProvider);

    final List<Map<String, dynamic>> navItems = [
      {"icon": "assets/icons/home.svg", "title": AppStrings.home},
      {"icon": "assets/icons/nearby.svg", "title": AppStrings.nearby},
      //{"icon": "assets/icons/search.svg", "title": AppStrings.search},
      {"icon": "assets/icons/panier.svg", "title": AppStrings.cart},
      {"icon": "assets/icons/order.svg", "title": AppStrings.orders},
      {"icon": "assets/icons/profile.svg", "title": AppStrings.profile},
    ];

    final bool isAuthenticated = state.authResponse != null;

    final List<Widget> screens = [
      const HomeScreen(),
      const NearbyStoresMapScreen(),
      //const SearchScreen(),
      const OrderDetailsScreen(),
      const OrdersScreen(),
      isAuthenticated
          ? const ProfileScreen(showCustomerOrderStats: true)
          : const SignInScreen(),
    ];

    return Scaffold(
      body: screens[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: AppTextStyles.labelSmall.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTextStyles.labelSmall,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surface,
        elevation: 8,
        onTap: (value) {
          ref.read(navIndexProvider.notifier).state = value;
        },
        items: List.generate(
          navItems.length,
          (index) => BottomNavigationBarItem(
            icon: SvgPicture.asset(
              navItems[index]["icon"],
              height: 28,
              width: 28,
              colorFilter: ColorFilter.mode(
                index == selectedIndex
                    ? AppColors.primary
                    : AppColors.textSecondary,
                BlendMode.srcIn,
              ),
            ),
            label: navItems[index]["title"],
          ),
        ),
      ),
    );
  }
}
