import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ecoplat/core/core.dart';
import '../models/order.dart';
import '../state/order_state.dart';
import '../../../auth/controller/sign_in_controller.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ordersControllerProvider);
    final stateAuth = ref.watch(signInControllerProvider); // SignInState

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.orders), centerTitle: true),
      body: _buildBody(context, ref, state, stateAuth),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    OrdersState state,
    SignInState stateAuth, 
  ) {
    // Check if user is authenticated
    if (stateAuth.authResponse?.userId == null) {
      return _buildAuthRequired(context, ref);
    }

    // Loading state
    if (state.loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Error state
    if (state.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: AppColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.error,
                style: AppTextStyles.headline5,
              ),
              const SizedBox(height: 8),
              Text(
                state.error!,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: AppStrings.retry,
                onPressed: () {
                  final userId = stateAuth.authResponse?.userId;
                  if (userId != null) {
                    ref.read(ordersControllerProvider.notifier).loadOrders(userId);
                  }
                },
                icon: Icons.refresh,
              ),
            ],
          ),
        ),
      );
    }

    // Empty state
    if (state.orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.noOrders,
                style: AppTextStyles.headline5,
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.noOrdersMessage,
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: AppStrings.browseProducts,
                onPressed: () {
                  ref.read(navIndexProvider.notifier).state = 0;
                },
                icon: Icons.shopping_bag,
              ),
            ],
          ),
        ),
      );
    }

    // Orders list
    return ListView.separated(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      separatorBuilder: (_, __) => const SizedBox(height: AppDimensions.paddingM),
      itemCount: state.orders.length,
      itemBuilder: (context, index) {
        return _buildOrderCard(context, state.orders[index]);
      },
    );
  }

  Widget _buildAuthRequired(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.paddingXL),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            border: Border.all(color: AppColors.accent),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline,
                size: AppDimensions.iconXL,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppDimensions.paddingM),
              Text(
                AppStrings.authRequired,
                style: AppTextStyles.headline5.copyWith(
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.paddingS),
              Text(
                AppStrings.pleaseLogin,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.paddingL),
              CustomButton(
                text: AppStrings.signIn,
                onPressed: () {
                  ref.read(navIndexProvider.notifier).state = 4;
                },
                icon: Icons.login,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to order details if needed
        },
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Order ID & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${AppStrings.orderNumber}${order.id}',
                    style: AppTextStyles.headline6,
                  ),
                  BookingStatusTag(status: order.status),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingS),

              // Date - FIXED: Using DateUtils.formatBookingDate
              Row(
                children: [
                  Text(
                    '${AppStrings.date}: ',
                    style: AppTextStyles.bodyMedium,
                  ),
                  Text(
                    AppDateUtils.formatBookingDate(order.dateCreated),
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingS),

              // Payment Method
              Row(
                children: [
                  Text(
                    'Paiement: ',
                    style: AppTextStyles.bodyMedium,
                  ),
                  Text(
                    order.paymentMethodTitle,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingS),

              // Total
              Row(
                children: [
                  Text(
                    '${AppStrings.total}: ',
                    style: AppTextStyles.bodyMedium,
                  ),
                  Text(
                    '${order.total} ${order.currency}',
                    style: AppTextStyles.priceSmall,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingM),

              // Products section
              const Divider(),
              const SizedBox(height: AppDimensions.paddingS),
              
              Text(
                AppStrings.products,
                style: AppTextStyles.labelLarge,
              ),
              const SizedBox(height: AppDimensions.paddingS),

              // Products list
              ...order.items.map(
                (item) => _buildItemRow(item),
              ),
              
              const SizedBox(height: AppDimensions.paddingS),
              const Divider(),
              const SizedBox(height: AppDimensions.paddingS),

              // Total again at bottom
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.orderTotal,
                    style: AppTextStyles.labelMedium,
                  ),
                  Text(
                    '${order.total} ${order.currency}',
                    style: AppTextStyles.price,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemRow(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingXS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              item.name,
              style: AppTextStyles.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppDimensions.paddingS),
          Expanded(
            flex: 1,
            child: Text(
              '${AppStrings.quantity}: ${item.quantity}',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: AppDimensions.paddingS),
          Expanded(
            flex: 1,
            child: Text(
              '${item.total}',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}