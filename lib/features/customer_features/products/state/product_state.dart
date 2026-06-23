import '../../../store_features/products/models/product.dart';

class ProductState {
  final List<Product> products;
  final bool isLoading;
  final String error;
  final int currentPage;
  final bool hasMore;
  final List<Product> featuredProducts;
  final bool isLoadingFeatured;

  ProductState({
    this.products = const [],
    this.isLoading = false,
    this.error = '',
    this.currentPage = 1,
    this.hasMore = true,
    this.featuredProducts = const [],
    this.isLoadingFeatured = false,
  });

  ProductState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? error,
    int? currentPage,
    bool? hasMore,
    List<Product>? featuredProducts,
    bool? isLoadingFeatured,
  }) {
    return ProductState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      featuredProducts: featuredProducts ?? this.featuredProducts,
      isLoadingFeatured: isLoadingFeatured ?? this.isLoadingFeatured,
    );
  }
}