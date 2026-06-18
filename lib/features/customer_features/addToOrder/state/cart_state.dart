

import '../../../store_features/products/models/product.dart';


class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,

  });

  double get totalPrice {
    double basePrice = double.tryParse(product.salePrice??"")??0.0;

    return basePrice * quantity;
  }

  CartItem copyWith({
    Product? product,
    int? quantity,

  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,

    );
  }
}

class CartState {
  final List<CartItem> items;
  final double totalAmount;
  final int totalItems;

  const CartState({
    this.items = const [],
    this.totalAmount = 0.0,
    this.totalItems = 0,
  });

  CartState copyWith({
    List<CartItem>? items,
    double? totalAmount,
    int? totalItems,
  }) {
    return CartState(
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      totalItems: totalItems ?? this.totalItems,
    );
  }
}