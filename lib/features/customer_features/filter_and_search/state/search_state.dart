

import '../../../store_features/products/models/product.dart';

class SearchProductsState {
  final bool isLoading;
  final List<Product> products;
  final String? errorMessage;

  SearchProductsState({
    this.isLoading = false,
    this.products = const [],
    this.errorMessage,
  });

  SearchProductsState copyWith({
    bool? isLoading,
    List<Product>? products,
    String? errorMessage,
  }) {
    return SearchProductsState(
      isLoading: isLoading ?? this.isLoading,
      products: products ?? this.products,
      errorMessage: errorMessage,
    );
  }
}