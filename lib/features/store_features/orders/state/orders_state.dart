import '../models/order_vendor.dart';

class VendorOrdersState {
  final List<OrderModelForCustomer> orders;
  final List<OrderModelForCustomer> filteredOrders;
  final bool isLoading;
  final String? error;
  final String currentStatus;
  final String searchQuery;

  VendorOrdersState({
    this.orders = const [],
    this.filteredOrders = const [],
    this.isLoading = false,
    this.error,
    this.currentStatus = 'all',
    this.searchQuery = '',
  });

  VendorOrdersState copyWith({
    List<OrderModelForCustomer>? orders,
    List<OrderModelForCustomer>? filteredOrders,
    bool? isLoading,
    String? error,
    String? currentStatus,
    String? searchQuery,
  }) {
    return VendorOrdersState(
      orders: orders ?? this.orders,
      filteredOrders: filteredOrders ?? this.filteredOrders,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentStatus: currentStatus ?? this.currentStatus,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
