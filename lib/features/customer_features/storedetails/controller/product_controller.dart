import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../store_features/products/models/product.dart';
import '../../../../services/products_service.dart';
import '../state/product_state.dart';

class ProductController extends StateNotifier<ProductState> {
  final ProductService _productService;

  ProductController(this._productService) : super(ProductState()) {
    _initialize();
  }

  void _initialize() async {
    await getProducts();
  }

  Future<void> getProducts({bool loadMore = false}) async {
    if (state.isLoading) return;

    final nextPage = loadMore ? state.currentPage + 1 : 1;

    state = state.copyWith(isLoading: true, error: '', currentPage: nextPage);

    try {
      final products = await _productService.getProducts(
        page: nextPage,
        status: 'publish',
      );

      state = state.copyWith(
        products: loadMore ? [...state.products, ...products] : products,
        isLoading: false,
        hasMore: products.isNotEmpty, 
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Get single product by ID
  Future<Product> getProductById(int productId) async {
    try {
      return await _productService.getProductById(productId);
    } catch (e) {
      throw Exception('Failed to load product: $e');
    }
  }

  // Get products by vendor/store
  Future<void> getProductsByStore(int vendorId) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: '');

    try {
      final products = await _productService.getProductsByStore(vendorId);
      for (var product in products) {
        debugPrint("Product : $product");
      }

      state = state.copyWith(
        products: products,
        isLoading: false,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Get products by category
  Future<void> getProductsByCategory(int categoryId) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: '');

    try {
      final products = await _productService.getProductsByCategory(categoryId);
      state = state.copyWith(
        products: products,
        isLoading: false,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Search products
  Future<void> searchProducts({String? query, int? categoryId}) async {
    if (state.isLoading) return;
    state = state.copyWith(products: [], isLoading: true, error: '');
    try {
      final products = await _productService.getProducts(
        searchQuery: query,
        categoryId: categoryId,
      );
      state = state.copyWith(
        products: products,
        isLoading: false,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Get products by tag
  Future<void> getProductsByTag(String tag) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: '');

    try {
      final products = await _productService.getProductsByTag(tag);
      state = state.copyWith(
        products: products,
        isLoading: false,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: '');
  }

  // Refresh products
  Future<void> refreshProducts() async {
    await getProducts(loadMore: false);
  }

  // Clear search results
  void clearSearch() {
    state = state.copyWith(products: []);
  }
}
