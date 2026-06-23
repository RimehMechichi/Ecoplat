import 'package:ecoplat/features/store_features/orders/models/order_vendor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../state/orders_state.dart';
import '../repository/orders_repo.dart';
import '../../../../core/providers/providers.dart';

class VendorOrdersController extends StateNotifier<VendorOrdersState> {
  final VendorOrdersRepository _repository;
  final Ref? _ref;

  VendorOrdersController(this._repository, [this._ref])
      : super(VendorOrdersState());

  Future<void> loadOrders(String token) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final orders = await _repository.getVendorOrders(token);
      state = state.copyWith(isLoading: false, orders: orders);
      _applyFilters();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setFilter(String status) {
    state = state.copyWith(currentStatus: status);
    _applyFilters();
  }

  void setSearch(String query) {
    state = state.copyWith(searchQuery: query);
    _applyFilters();
  }

  void _applyFilters() {
    List<OrderModelForCustomer> filtered = state.orders;

    if (state.currentStatus != 'all') {
      filtered = filtered.where((order) {
        return order.status.toLowerCase() == state.currentStatus.toLowerCase();
      }).toList();
    }

    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      filtered = filtered.where((order) {
        final billing = order.billing;
        final fullName =
            "${billing.firstName} ${billing.lastName}".toLowerCase();
        final orderId = order.id.toString();
        return fullName.contains(query) || orderId.contains(query);
      }).toList();
    }

    state = state.copyWith(filteredOrders: filtered);
  }

  Future<void> updateStatus({
    required int orderId,
    required String newStatus,
    required String token,
    required String customerId,
    required String customerName,
  }) async {
    try {
      final order = state.orders.firstWhere(
        (o) => o.id == orderId,
        orElse: () => throw Exception('Order not found'),
      );

      final oldStatus = order.status;

      await _repository.updateOrderStatus(
        orderId: orderId,
        status: newStatus,
        token: token,
      );

      // ✅ NOTIFICATIONS
      if (_ref != null) {
        try {
          final notificationService = _ref.read(notificationServiceProvider); // ✅ FIXED: removed unnecessary !

          final statusLabels = {
            'pending': 'en attente',
            'processing': 'en preparation',
            'on-hold': 'en pause',
            'completed': 'terminee',
            'cancelled': 'annulee',
            'refunded': 'remboursee',
            'failed': 'echouee',
          };
          final statusLabel = statusLabels[newStatus] ?? newStatus;

          await notificationService.notifyCustomerOrderStatus(
            orderId: orderId.toString(),
            status: newStatus,
            statusLabel: statusLabel,
            customerId: customerId,
          );

          // ✅ FIXED: use order.vendorId instead of order.storeId
          if (newStatus == 'completed' && oldStatus != 'completed') {
            await notificationService.notifyVendorOrderCompleted(
              orderId: orderId.toString(),
              customerName:
                  customerName.isNotEmpty ? customerName : 'Client',
              vendorId: order.vendorId,
            );
          }

          if (newStatus == 'cancelled' && oldStatus != 'cancelled') {
            await notificationService.notifyVendorOrderCancelled(
              orderId: orderId.toString(),
              customerName:
                  customerName.isNotEmpty ? customerName : 'Client',
              vendorId: order.vendorId,
            );
          }
        } catch (e) {
          debugPrint('Notification error: $e');
        }
      }

      await loadOrders(token);
    } catch (e) {
      state = state.copyWith(error: "Failed to update status: $e");
    }
  }
}