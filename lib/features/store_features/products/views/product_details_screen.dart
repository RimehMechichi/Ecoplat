import 'package:ecoplat/components/category_tag.dart';
import 'package:ecoplat/core/constants/constants.dart';
import 'package:ecoplat/core/services/snackbar_service.dart';
import 'package:ecoplat/core/theme/app_colors.dart';
import 'package:ecoplat/features/store_features/products/controller/store_products_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import 'package:ecoplat/features/store_features/products/views/store_product_edit_screen.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(100)),
              ),
              backgroundColor: Colors.black.withValues(alpha: 0.5),
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            AspectRatio(
              aspectRatio: 1.5, // Square for now, or 4/3
              child: Container(
                width: double.infinity,
                color: Colors.grey[200],
                child: product.images.isNotEmpty
                    ? Image.network(
                        product.images.first.src,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) =>
                            const Center(child: Icon(Icons.error)),
                      )
                    : const Center(
                        child: Icon(Icons.image, size: 64, color: Colors.grey),
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Categories & Status
                  Row(
                    children: [
                      CategoryTag(name: product.mainCategoryName),
                      const Spacer(),
                      _buildStatusBadge(product.status),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Name
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Prices
                  Row(
                    children: [
                      if (product.onSale &&
                          product.regularPrice.isNotEmpty) ...[
                        Text(
                          "${product.regularPrice} DT",
                          style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        "${product.displayPrice} DT",
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Informations section
                  _buildSectionTitle(context, "Informations"),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    Icons.inventory_2,
                    "Stock",
                    product.stockStatus == 'instock'
                        ? 'En stock'
                        : 'Rupture de stock',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    Icons.inventory_2_sharp,
                    "Quantité",
                    product.stockQuantity.toString(),
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    Icons.shopping_bag,
                    "Vente",
                    product.purchasable ? 'Achetable' : 'Non achetable',
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Description
                  if (product.shortDescription.isNotEmpty) ...[
                    _buildSectionTitle(context, "Description courte"),
                    const SizedBox(height: 8),
                    Text(
                      product.cleanShortDescription,
                      style: TextStyle(color: Colors.grey[700], height: 1.5),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (product.description.isNotEmpty) ...[
                    _buildSectionTitle(context, "Description complète"),
                    const SizedBox(height: 8),
                    Text(
                      product.cleanDescription,
                      style: TextStyle(color: Colors.grey[700], height: 1.5),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(defaultPadding),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmDeleteProduct(context, ref),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Supprimer'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              StoreProductEditScreen(product: product),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text("Modifier"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteProduct(
    BuildContext context,
    WidgetRef ref,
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
      Navigator.pop(context);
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

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Text("$label:", style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        Text(value),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status) {
      case 'publish':
        color = Colors.green;
        label = "Publié";
        break;
      case 'pending':
        color = Colors.orange;
        label = "En attente";
        break;
      case 'draft':
        color = Colors.grey;
        label = "Brouillon";
        break;
      default:
        color = Colors.black;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
