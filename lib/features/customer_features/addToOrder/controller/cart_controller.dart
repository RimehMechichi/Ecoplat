import 'package:flutter_riverpod/legacy.dart';

import '../../../store_features/products/models/product.dart';
import '../state/cart_state.dart';

class CartController extends StateNotifier<CartState> {
  CartController() : super(CartState());

  void addToCart(Product product, {int quantity = 1}) {
    if (!product.canAddQuantity(quantity)) return;

    final existingItemIndex = state.items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingItemIndex != -1) {
      final updatedItems = List<CartItem>.from(state.items);
      final existingItem = updatedItems[existingItemIndex];
      final requestedQuantity = existingItem.quantity + quantity;

      updatedItems[existingItemIndex] = existingItem.copyWith(
        quantity: _capQuantity(product, requestedQuantity),
      );

      _updateState(updatedItems);
      return;
    }

    final newItem = CartItem(
      product: product,
      quantity: _capQuantity(product, quantity),
    );
    _updateState([...state.items, newItem]);
  }

  void removeFromCart(int productId) {
    final updatedItems = state.items
        .where((item) => item.product.id != productId)
        .toList();

    _updateState(updatedItems);
  }

  void updateQuantity(int productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(productId);
      return;
    }

    final updatedItems = state.items.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(quantity: _capQuantity(item.product, newQuantity));
      }
      return item;
    }).toList();

    _updateState(updatedItems);
  }

  void clearCart() {
    state = CartState();
  }

  bool isInCart(Product product) {
    return state.items.any((item) => item.product.id == product.id);
  }

  int getProductQuantity(Product product) {
    final item = state.items.firstWhere(
      (item) => item.product.id == product.id,
      orElse: () => CartItem(product: product, quantity: 0),
    );
    return item.quantity;
  }

  int _capQuantity(Product product, int requestedQuantity) {
    if (!product.hasLimitedQuantity) return requestedQuantity;
    final availableQuantity = product.availableQuantity ?? 0;
    if (availableQuantity <= 0) return 0;
    return requestedQuantity.clamp(1, availableQuantity).toInt();
  }

  void _updateState(List<CartItem> items) {
    final sanitizedItems = items
        .where((item) => !item.product.isOutOfStock && item.quantity > 0)
        .map(
          (item) => item.copyWith(
            quantity: _capQuantity(item.product, item.quantity),
          ),
        )
        .where((item) => item.quantity > 0)
        .toList();

    final totalAmount = sanitizedItems.fold(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );
    final totalItems = sanitizedItems.fold(
      0,
      (sum, item) => sum + item.quantity,
    );

    state = state.copyWith(
      items: sanitizedItems,
      totalAmount: totalAmount,
      totalItems: totalItems,
    );
  }
}
