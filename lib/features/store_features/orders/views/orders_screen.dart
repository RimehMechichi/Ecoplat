import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import '../components/card_order.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
    });
  }

  Future<void> _loadOrders() async {
    final authState = ref.read(signInControllerProvider);
    final token = authState.authResponse?.token;
    if (token != null) {
      await ref.read(vendorOrdersControllerProvider.notifier).loadOrders(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(vendorOrdersControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.orders,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
      ),
      body: Builder(
        builder: (context) {
          if (ordersState.isLoading && ordersState.orders.isEmpty) {
            return const LoadingWidget(message: AppStrings.loadingOrders);
          }
          if (ordersState.error != null) {
            return ErrorStateWidget(
              message: ordersState.error!,
              onRetry: _loadOrders,
              buttonText: AppStrings.retry,
            );
          }
          if (ordersState.orders.isEmpty) {
            return EmptyStateWidget(
              title: AppStrings.noOrders,
              message: AppStrings.noStoreOrdersMessage,
              icon: Icons.shopping_bag_outlined,
              buttonText: AppStrings.refresh,
              onButtonPressed: _loadOrders,
            );
          }

          final orders = ordersState.orders;
          return RefreshIndicator(
            onRefresh: _loadOrders,
            color: AppColors.primary,
            backgroundColor: AppColors.background,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: orders.length,
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              itemBuilder: (context, index) {
                final order = orders[index];
                return CardOrder(order: order);
              },
            ),
          );
        },
      ),
    );
  }
}