import 'package:ecoplat/features/store_features/orders/models/order_entity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/providers.dart';
import '../../../../services/order_service.dart';

import '../state/order_state.dart';

class OrdersController extends StateNotifier<OrdersState> {
  final OrdersService service;
  final Ref ref;

  OrdersController(this.service, this.ref) : super(OrdersState(loading: false, orders: [])) {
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
      state = state.copyWith(
        loading: false,
        orders: [...state.orders, newOrder],
        error: null,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}