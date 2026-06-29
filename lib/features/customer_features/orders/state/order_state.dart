import '../models/order.dart';

class OrdersState {
  final bool loading;
  final List<OrderModel> orders;
  final String? error;
  final int? loadedCustomerId;

  OrdersState({
    this.loading = false,
    this.orders = const [],
    this.error,
    this.loadedCustomerId,
  });

  OrdersState copyWith({
    bool? loading,
    List<OrderModel>? orders,
    String? error,
    int? loadedCustomerId,
  }) {
    return OrdersState(
      loading: loading ?? this.loading,
      orders: orders ?? this.orders,
      error: error,
      loadedCustomerId: loadedCustomerId ?? this.loadedCustomerId,
    );
  }
}
