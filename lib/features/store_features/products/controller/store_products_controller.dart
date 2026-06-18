import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/product.dart';
import 'dart:io';
import '../../../../../core/providers.dart';
import 'package:ecoplat/services/products_service.dart';

final storeProductsControllerProvider =
    StateNotifierProvider<StoreProductsController, AsyncValue<List<Product>>>((
      ref,
    ) {
      final productService = ref.read(productServiceProvider);
      final authState = ref.read(signInControllerProvider);
      return StoreProductsController(
        productService,
        authState.authResponse?.token,
      );
    });

class StoreProductsController extends StateNotifier<AsyncValue<List<Product>>> {
  final ProductService productService;
  final String? token;
  String currentStatus = 'all';

  StoreProductsController(this.productService, this.token)
    : super(const AsyncValue.loading()) {
    loadProducts();
  }

  Future<void> loadProducts({String status = 'all'}) async {
    if (token == null) {
      state = const AsyncValue.error(
        "User not authenticated",
        StackTrace.empty,
      );
      return;
    }

    currentStatus = status;
    state = const AsyncValue.loading();

    try {
      final products = await productService.getMyProducts(
        token: token!,
        status: status,
      );
      state = AsyncValue.data(products);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void filterProducts(String status) {
    loadProducts(status: status);
  }

  Future<void> updateProductWithImages({
    required int productId,
    required Map<String, dynamic> updateData,
    List<File> newImages = const [],
    List<int> existingImageIds = const [],
  }) async {
    if (token == null) return;

    try {
      // 1. Upload new images
      List<int> newImageIds = [];
      for (var imageFile in newImages) {
        final id = await productService.uploadImage(imageFile, token!);
        newImageIds.add(id);
      }

      // 2. Prepare images payload (replace strategy)
      // Dokan/WC usually expects a list of {id: X} to REPLACE the current set.
      final allImageIds = [...existingImageIds, ...newImageIds];

      final Map<String, dynamic> finalData = Map.from(updateData);
      if (allImageIds.isNotEmpty) {
        finalData['images'] = allImageIds.map((id) => {'id': id}).toList();
      } else {
        // If explicitly clearing all images? Or just keeping existing if emtpy?
        // If we want to support clearing images, we'd send empty list.
        // For now, let's assume if we passed empty lists for both, we might might not want to touch images?
        // But our UI logic will pass current list. So empty means empty.
        // However, to be safe, only add 'images' key if we have IDs or if we explicitly want to clear.
        // Let's add it if we have modified something.
        finalData['images'] = allImageIds.map((id) => {'id': id}).toList();
      }

      // 3. Update Product
      await productService.updateProduct(productId, finalData, token!);

      // 4. Refresh List
      loadProducts(status: currentStatus);
    } catch (e, stack) {
      // We might want to expose this error to the UI via a separate state or standardizing state
      state = AsyncValue.error(e, stack);
      // Constructing state as error will show error screen on the list.
      // Ideally we should use a separate state for "action in progress" or return result to UI.
      // But for this simple implementation, throwing or handling locally is okay.
      rethrow;
    }
  }
}
