import 'package:ecoplat/features/store_features/orders/models/order_vendor.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../state/orders_state.dart';
import '../reposetory/orders_repo.dart';

class VendorOrdersController extends StateNotifier<VendorOrdersState> {
  final VendorOrdersRepository _repository;

  VendorOrdersController(this._repository) : super(VendorOrdersState());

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

    // 1. Filter by Status
    if (state.currentStatus != 'all') {
      filtered = filtered.where((order) {
        return order.status.toLowerCase() == state.currentStatus.toLowerCase();
      }).toList();
    }

    // 2. Filter by Search Query
    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      filtered = filtered.where((order) {
        final billing = order.billing;
        final fullName = "${billing.firstName} ${billing.lastName}"
            .toLowerCase();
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
  }) async {
    try {
      await _repository.updateOrderStatus(
        orderId: orderId,
        status: newStatus,
        token: token,
      );
      // Reload orders to reflect changes
      await loadOrders(token);
    } catch (e) {
      state = state.copyWith(error: "Failed to update status: $e");
    }
  }
}
