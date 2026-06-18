


import 'package:flutter_riverpod/legacy.dart';

import '../../../../services/products_service.dart';
import '../state/search_state.dart';




class SearchProductsController extends StateNotifier<SearchProductsState> {
  final ProductService _service;

  SearchProductsController(this._service) : super(SearchProductsState());

  Future<void> getAllProducts() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final products = await _service.getProducts();
      state = state.copyWith(isLoading: false, products: products);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> searchProducts(String query) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final products = await _service.getProducts(searchQuery: query);
      state = state.copyWith(isLoading: false, products: products);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}


