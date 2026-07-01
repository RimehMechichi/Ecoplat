import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/store_features/products/controller/store_products_controller.dart';
import 'package:ecoplat/features/store_features/products/models/product.dart';
import 'package:ecoplat/features/store_features/products/views/product_details_screen.dart';

class StoreProductsScreen extends ConsumerWidget {
  const StoreProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(storeProductsControllerProvider);
    final controller = ref.read(storeProductsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.myProducts, style: AppTextStyles.headline5),
        centerTitle: true,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingL,
              vertical: AppDimensions.paddingS,
            ),
            child: Row(
              children: [
                _buildFilterChip(context, controller, AppStrings.all, "all"),
                const SizedBox(width: AppDimensions.paddingS),
                _buildFilterChip(
                  context,
                  controller,
                  AppStrings.published,
                  "publish",
                ),
                const SizedBox(width: AppDimensions.paddingS),
                _buildFilterChip(
                  context,
                  controller,
                  AppStrings.pending,
                  "pending",
                ),
                const SizedBox(width: AppDimensions.paddingS),
                _buildFilterChip(
                  context,
                  controller,
                  AppStrings.draft,
                  "draft",
                ),
              ],
            ),
          ),
          Expanded(
            child: productsAsync.when(
              data: (products) {
                if (products.isEmpty) {
                  return EmptyStateWidget(
                    title: AppStrings.noProductsFound,
                    message: AppStrings.noProductsMessage,
                    icon: Icons.inventory_2_outlined,
                    buttonText: AppStrings.refresh,
                    onButtonPressed: () => controller.loadProducts(),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => controller.loadProducts(),
                  color: AppColors.primary,
                  backgroundColor: AppColors.background,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppDimensions.paddingS),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _buildProductItem(context, ref, product);
                    },
                  ),
                );
              },
              loading: () => const GridShimmer(itemCount: 6, crossAxisCount: 1),
              error: (err, stack) => ErrorStateWidget(
                message: err.toString(),
                onRetry: () => controller.loadProducts(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    StoreProductsController controller,
    String label,
    String status,
  ) {
    final isSelected = controller.currentStatus == status;
    return ChoiceChip(
      label: Text(
        label,
        style: AppTextStyles.bodySmall.copyWith(
          color: isSelected ? Colors.white : AppColors.textSecondary,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          controller.filterProducts(status);
        }
      },
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
      ),
    );
  }

  Widget _buildProductItem(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingL,
        vertical: AppDimensions.paddingS,
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            image: product.images.isNotEmpty
                ? DecorationImage(
                    image: NetworkImage(product.images.first.src),
                    fit: BoxFit.cover,
                  )
                : null,
            color: AppColors.background,
          ),
          child: product.images.isEmpty
              ? Icon(Icons.image, color: AppColors.textHint)
              : null,
        ),
        title: Text(
          product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${product.price} DT', style: AppTextStyles.bodySmall),
            Text(
              '${AppStrings.status}: ${_getStatusLabel(product.status)}',
              style: TextStyle(
                color: _getStatusColor(product.status),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Supprimer',
              onPressed: () => _confirmDeleteProduct(context, ref, product),
              icon: const Icon(Icons.delete_outline),
              color: AppColors.error,
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: AppDimensions.iconS,
              color: AppColors.textSecondary,
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailsScreen(product: product),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteProduct(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer le produit'),
        content: Text(
          'Voulez-vous supprimer "${product.name}" de votre boutique ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref
          .read(storeProductsControllerProvider.notifier)
          .deleteProduct(product.id);
      if (!context.mounted) return;
      SnackbarService.showSuccess(context, 'Produit supprime avec succes');
    } catch (e) {
      if (!context.mounted) return;
      SnackbarService.showError(
        context,
        'Erreur lors de la suppression du produit: ${_cleanError(e)}',
      );
    }
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'publish':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'draft':
        return AppColors.textHint;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'publish':
        return AppStrings.published;
      case 'pending':
        return AppStrings.pending;
      case 'draft':
        return AppStrings.draft;
      default:
        return status;
    }
  }
}
