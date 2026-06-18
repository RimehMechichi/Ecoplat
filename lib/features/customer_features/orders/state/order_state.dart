

import '../models/order.dart';

class OrdersState {
  final bool loading;
  final List<OrderModel> orders;
  final String? error;


  OrdersState({
    this.loading = false,
    this.orders = const [],
    this.error,
  });


  OrdersState copyWith({
    bool? loading,
    List<OrderModel>? orders,
    String? error,
  }) {
    return OrdersState(
      loading: loading ?? this.loading,
      orders: orders ?? this.orders,
      error: error,
    );
  }
}
