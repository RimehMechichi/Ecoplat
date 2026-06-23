import 'package:ecoplat/features/store_features/orders/models/order_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/core.dart';
import '../../../../services/order_service.dart';
import '../state/order_state.dart';

class OrdersController extends StateNotifier<OrdersState> {
  final OrdersService service;
  final Ref ref;

  OrdersController(this.service, this.ref)
      : super(OrdersState(loading: false, orders: [])) {
    _init();
  }

  Future<void> _init() async {
    try {
      final userId = ref.read(signInControllerProvider).authResponse?.userId;
      if (userId != null) {
        await loadOrders(userId);
      } else {
        state = state.copyWith(loading: false, error: 'User not signed in');
      }
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> loadOrders(int customerId) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final orders = await service.getOrdersByCustomerId(customerId);
      state = state.copyWith(loading: false, orders: orders);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> addOrder(OrderEntity order) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final newOrder = await service.addOrder(order);

      // ✅ NOTIFICATIONS
      try {
        final notificationService = ref.read(notificationServiceProvider);

        // ✅ FIXED: OrderEntity has no storeId/billing — use available fields
        // Get vendor ID from the first cart item's store (if products list is not empty)
        final vendorId = order.products.isNotEmpty
            ? order.products.first.product.store.id.toString()
            : '0';

        final customerId = order.customerId.toString();

        // ✅ FIXED: OrderEntity has flat firstName/lastName fields, not a billing object
        final customerName =
            '${order.firstName} ${order.lastName}'.trim();

        // Notify vendor about new order
        await notificationService.notifyVendorNewOrder(
          orderId: newOrder.id.toString(),
          customerName: customerName.isNotEmpty ? customerName : 'Client',
          totalAmount: double.tryParse(newOrder.total) ?? 0.0,
          vendorId: vendorId,
        );

        // Notify customer about order confirmation
        await notificationService.notifyCustomerOrderStatus(
          orderId: newOrder.id.toString(),
          status: 'pending',
          statusLabel: 'en attente de confirmation',
          customerId: customerId,
        );
      } catch (e) {
        debugPrint('Notification error: $e');
      }

      state = state.copyWith(
        loading: false,
        orders: [...state.orders, newOrder],
        error: null,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> updateOrderStatusFromVendor({
    required int orderId,
    required String newStatus,
    required String statusLabel,
    required String customerId,
    required String customerName,
  }) async {
    try {
      try {
        final notificationService = ref.read(notificationServiceProvider);
        await notificationService.notifyCustomerOrderStatus(
          orderId: orderId.toString(),
          status: newStatus,
          statusLabel: statusLabel,
          customerId: customerId,
        );
      } catch (e) {
        debugPrint('Notification error: $e');
      }
    } catch (e) {
      // Handle error
    }
  }
}