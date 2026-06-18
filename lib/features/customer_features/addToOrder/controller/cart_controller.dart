
import 'package:flutter_riverpod/legacy.dart';

import '../../../store_features/products/models/product.dart';

import '../state/cart_state.dart';



class CartController extends StateNotifier<CartState> {
  CartController() : super(CartState());


  void addToCart(Product product, {int quantity = 1}) {
    final existingItemIndex = state.items.indexWhere((item) =>
    item.product.id == product.id) ;
    if (existingItemIndex != -1) {
      // Produit déjà dans le panier, augmenter la quantité
      final updatedItems = List<CartItem>.from(state.items);
      final existingItem = updatedItems[existingItemIndex];
      updatedItems[existingItemIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );

      _updateState(updatedItems);
    } else {

      final newItem = CartItem(
        product: product,
        quantity: quantity,

      );
      final updatedItems = [...state.items, newItem];
      _updateState(updatedItems);
    }
  }

  // Supprimer un produit du panier
  void removeFromCart(int productId, ) {
    final updatedItems = state.items.where((item) =>
    !(item.product.id == productId ))
        .toList();

    _updateState(updatedItems);
  }

  // Mettre à jour la quantité
  void updateQuantity(int productId, int newQuantity, ) {
    if (newQuantity <= 0) {
      removeFromCart(productId,);
      return;
    }

    final updatedItems = state.items.map((item) {
      if (item.product.id == productId ) {
        return item.copyWith(quantity: newQuantity);
      }
      return item;
    }).toList();

    _updateState(updatedItems);
  }

  // Vider le panier
  void clearCart() {
    state = CartState();
  }

  // Vérifier si un produit est dans le panier
  bool isInCart(Product product) {
    return state.items.any((item) =>
    item.product.id == product.id);
  }

  // Obtenir la quantité d'un produit
  int getProductQuantity(Product product) {
    final item = state.items.firstWhere((item) =>
    item.product.id == product.id ,
      orElse: () => CartItem(product: product, quantity: 0),
    );
    return item.quantity;
  }

  // Mettre à jour l'état
  void _updateState(List<CartItem> items) {
    final totalAmount = items.fold(0.0, (sum, item) => sum + item.totalPrice);
    final totalItems = items.fold(0, (sum, item) => sum + item.quantity);

    state = state.copyWith(
      items: items,
      totalAmount: totalAmount,
      totalItems: totalItems,
    );
  }


}