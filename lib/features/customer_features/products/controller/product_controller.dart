import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../store_features/products/models/product.dart';
import '../../../../services/products_service.dart';
import '../state/product_state.dart';
import '../../../../core/providers/providers.dart';

class ProductController extends StateNotifier<ProductState> {
  final ProductService _productService;
  final Ref _ref;

  ProductController(this._productService, this._ref) : super(ProductState()) {
    _initialize();
  }

  void _initialize() async {
    await getProducts();
  }

  Future<void> createProduct({
    required Map<String, dynamic> productData,
    required String token,
    required String storeName,
    required int storeId,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // ✅ FIXED: Pass parameters positionally, not as named parameters
      final product = await _productService.createProduct(
        productData,  // First positional argument
        token,        // Second positional argument
      );

      // ✅ NOTIFICATION: Notify customers about new product
      try {
        final notificationService = _ref.read(notificationServiceProvider);
        await notificationService.notifyCustomersNewProduct(
          productName: product.name,
          storeName: storeName,
          productId: product.id.toString(),
          storeId: storeId.toString(),
        );
      } catch (e) {
        debugPrint('Notification error: $e');
      }

      state = state.copyWith(
        isLoading: false,
        products: [...state.products, product],
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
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

  Future<Product> getProductById(int productId) async {
    try {
      return await _productService.getProductById(productId);
    } catch (e) {
      throw Exception('Failed to load product: $e');
    }
  }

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

  Future<void> getProductsByCategory(int categoryId) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: '');

    try {
      final products =
          await _productService.getProductsByCategory(categoryId);
      state = state.copyWith(
        products: products,
        isLoading: false,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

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

  void clearError() {
    state = state.copyWith(error: '');
  }

  Future<void> refreshProducts() async {
    await getProducts(loadMore: false);
  }

  void clearSearch() {
    state = state.copyWith(products: []);
  }
}