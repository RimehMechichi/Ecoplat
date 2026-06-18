import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../store_features/products/models/product.dart';
import '../../../../services/products_service.dart';
import '../state/product_state.dart';

class ProductsStoreController extends StateNotifier<ProductState> {

  final ProductService _productService;
  final int storeId;

  ProductsStoreController(this._productService, this.storeId) : super(ProductState()) {
    _init();
  }

  void _init() {
    getProductsByStore();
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
  Future<void> getProductsByStore() async {
    if (state.isLoading) return;

    state = state.copyWith(
      isLoading: true,
      error: '',
    );

    try {
      final products = await _productService.getProductsByStore(storeId);
      for (var product in products) {
        debugPrint("Product : $product");
      }

      state = state.copyWith(
        products: products,
        isLoading: false,
        currentPage: 1,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }


}