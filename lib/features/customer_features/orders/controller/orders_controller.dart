import 'package:ecoplat/features/store_features/orders/models/order_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/core.dart';
import '../../../../services/order_service.dart';
import '../models/order.dart';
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
      final authState = ref.read(signInControllerProvider);
      final authResponse = authState.authResponse;
      final isCustomer = authResponse != null && !authResponse.hasStore;

      if (authResponse == null) {
        state = state.copyWith(loading: false, error: 'User not signed in');
      } else if (isCustomer) {
        await loadOrders(authResponse.userId);
      } else {
        state = OrdersState(loading: false, orders: const []);
      }
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> loadOrders(int customerId) async {
    final shouldClearOrders =
        state.loadedCustomerId != null && state.loadedCustomerId != customerId;

    state = state.copyWith(
      loading: true,
      orders: shouldClearOrders ? const [] : null,
      error: null,
    );
    try {
      final orders = await service.getOrdersByCustomerId(customerId);
      state = state.copyWith(
        loading: false,
        orders: orders,
        loadedCustomerId: customerId,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> ensureLoadedForCustomer(int customerId) async {
    if (state.loading || state.loadedCustomerId == customerId) return;
    await loadOrders(customerId);
  }

  Future<OrderModel> getOrderById(int orderId) {
    return service.getOrderById(orderId);
  }

  Future<OrderModel> addOrder(
    OrderEntity order, {
    bool sendNotifications = true,
  }) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final newOrder = await service.addOrder(order);

      // ✅ NOTIFICATIONS
      if (sendNotifications) {
        try {
          final notificationService = ref.read(notificationServiceProvider);

          // ✅ FIXED: OrderEntity has no storeId/billing — use available fields
          // Get vendor ID from the first cart item's store (if products list is not empty)
          final vendorId = order.products.isNotEmpty
              ? order.products.first.product.store.id.toString()
              : '0';

          final customerId = order.customerId.toString();

          // ✅ FIXED: OrderEntity has flat firstName/lastName fields, not a billing object
          final customerName = '${order.firstName} ${order.lastName}'.trim();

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
      }

      state = state.copyWith(
        loading: false,
        orders: [...state.orders, newOrder],
        loadedCustomerId: order.customerId,
        error: null,
      );
      return newOrder;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> cancelOrder(int orderId) async {
    state = state.copyWith(loading: true, error: null);
    try {
      await service.cancelOrder(orderId);
      state = state.copyWith(
        loading: false,
        orders: state.orders.where((order) => order.id != orderId).toList(),
        error: null,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> notifyOrderCreated({
    required OrderEntity order,
    required OrderModel createdOrder,
    String status = 'pending',
    String statusLabel = 'en attente de confirmation',
  }) async {
    try {
      final notificationService = ref.read(notificationServiceProvider);
      final vendorId = order.products.isNotEmpty
          ? order.products.first.product.store.id.toString()
          : '0';
      final customerId = order.customerId.toString();
      final customerName = '${order.firstName} ${order.lastName}'.trim();

      await notificationService.notifyVendorNewOrder(
        orderId: createdOrder.id.toString(),
        customerName: customerName.isNotEmpty ? customerName : 'Client',
        totalAmount: double.tryParse(createdOrder.total) ?? 0.0,
        vendorId: vendorId,
      );

      await notificationService.notifyCustomerOrderStatus(
        orderId: createdOrder.id.toString(),
        status: status,
        statusLabel: statusLabel,
        customerId: customerId,
      );
    } catch (e) {
      debugPrint('Notification error: $e');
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
