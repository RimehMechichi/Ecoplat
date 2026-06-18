

import 'package:flutter_riverpod/legacy.dart';

import '../../../store_features/products/models/category.dart';
import '../../../../services/categories_service.dart';


/// État du controller
class CategoriesState {
  final bool isLoading;
  final List<Category> categories;
  final String? errorMessage;

  CategoriesState({
    this.isLoading = false,
    this.categories = const [],
    this.errorMessage,
  });

  CategoriesState copyWith({
    bool? isLoading,
    List<Category>? categories,
    String? errorMessage,
  }) {
    return CategoriesState(
      isLoading: isLoading ?? this.isLoading,
      categories: categories ?? this.categories,
      errorMessage: errorMessage,
    );
  }
}

/// Controller Riverpod
class CategoriesController extends StateNotifier<CategoriesState> {
  final CategoryService _service;

  CategoriesController(this._service) : super(CategoriesState()) {
    getCategories(); // ✅ charge les catégories au démarrage
  }

  Future<void> getCategories() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final categories = await _service.getCategories();
      state = state.copyWith(isLoading: false, categories: categories);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

/// Provider global
final categoriesControllerProvider =
StateNotifierProvider<CategoriesController, CategoriesState>((ref) {
  return CategoriesController(CategoryService());
});
