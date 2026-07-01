import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ecoplat/core/core.dart';

import 'package:ecoplat/features/profile/views/user_profile/profile_screen.dart';
import 'package:ecoplat/features/store_features/products/views/add_product_screen.dart';
import 'package:ecoplat/features/store_features/dashboard/views/dashboard_screen.dart';
import 'package:ecoplat/features/store_features/orders/views/orders_screen.dart';
import 'package:ecoplat/features/store_features/products/views/store_products_screen.dart';

class TabNavigatorStore extends ConsumerWidget {
  const TabNavigatorStore({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navIndexProvider);

    final List<Map<String, dynamic>> navItems = [
      {"icon": "assets/icons/dashboard.svg", "title": AppStrings.dashboard},
      {"icon": "assets/icons/add.svg", "title": AppStrings.add},
      {"icon": "assets/icons/list.svg", "title": AppStrings.products},
      {"icon": "assets/icons/order.svg", "title": AppStrings.orders},
      {"icon": "assets/icons/profile.svg", "title": AppStrings.profile},
    ];

    final List<Widget> screens = [
      const DashboardScreenStore(),
      const AddProductScreen(),
      const StoreProductsScreen(),
      const OrdersScreen(),
      const ProfileScreen(showCustomerOrderStats: false),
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
