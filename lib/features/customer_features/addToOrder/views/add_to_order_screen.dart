import 'package:ecoplat/components/app_cached_image.dart';
import 'package:ecoplat/components/category_tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/providers/providers.dart';
import '../../../store_features/products/models/product.dart';
import '../../orderDetails/views/order_details_screen.dart';

class AddToOrderScreen extends ConsumerStatefulWidget {
  final Product product;

  const AddToOrderScreen({super.key, required this.product});

  @override
  ConsumerState<AddToOrderScreen> createState() => _AddToOrderScreenState();
}

class _AddToOrderScreenState extends ConsumerState<AddToOrderScreen> {
  int numOfItems = 1;

  bool get _isOutOfStock => widget.product.isOutOfStock;

  bool get _canIncrease {
    if (_isOutOfStock) return false;
    final availableQuantity = widget.product.availableQuantity;
    return availableQuantity == null || numOfItems < availableQuantity;
  }

  double get _unitPrice {
    return double.tryParse(widget.product.displayPrice) ?? 0;
  }

  double get totalAmount => _unitPrice * numOfItems;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(100)),
              ),
              backgroundColor: Colors.black.withValues(alpha: 0.5),
              padding: EdgeInsets.zero,
            ),
            onPressed: () => Navigator.pop(context),
            child: const Icon(Icons.close, color: Colors.white),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.33,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Opacity(
                      opacity: _isOutOfStock ? 0.45 : 1,
                      child: AppCachedImage(
                        imageUrl: widget.product.firstImageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (_isOutOfStock)
                      Container(color: Colors.black.withValues(alpha: 0.2)),
                    if (_isOutOfStock)
                      const Center(
                        child: _StockBadge(label: 'Rupture de stock'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: defaultPadding),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.product.cleanShortDescription,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.product.categories
                          .map((category) => CategoryTag(name: category.name))
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (widget.product.onSale &&
                            widget.product.regularPrice.isNotEmpty) ...[
                          Text(
                            '${widget.product.regularPrice} DT',
                            style: Theme.of(context).textTheme.labelLarge!
                                .copyWith(
                                  color: Colors.red,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: Colors.red,
                                ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Text(
                          '${widget.product.displayPrice} DT',
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge!.copyWith(color: primaryColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.product.stockLabel,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: _isOutOfStock ? Colors.red : primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Description',
                      maxLines: 1,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.product.cleanDescription,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 180),
                  ],
                ),
              ),
            ],
          ),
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 40,
                  width: 40,
                  child: ElevatedButton(
                    onPressed: numOfItems > 1
                        ? () => setState(() => numOfItems--)
                        : null,
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Icon(Icons.remove),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding,
                  ),
                  child: Text(
                    numOfItems.toString().padLeft(2, '0'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                SizedBox(
                  height: 40,
                  width: 40,
                  child: ElevatedButton(
                    onPressed: _canIncrease
                        ? () => setState(() => numOfItems++)
                        : null,
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Icon(Icons.add),
                  ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding),
            ElevatedButton(
              onPressed: _isOutOfStock ? null : _addToCart,
              child: Text(
                _isOutOfStock
                    ? 'Rupture de stock'
                    : 'Ajouter a la commande ${totalAmount.toStringAsFixed(2)} DT',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart() {
    final cartController = ref.read(cartControllerProvider.notifier);
    final currentCartQuantity = cartController.getProductQuantity(
      widget.product,
    );
    final requestedQuantity = currentCartQuantity + numOfItems;

    if (!widget.product.canAddQuantity(requestedQuantity)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Quantite disponible: ${widget.product.availableQuantity ?? 0}',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    cartController.addToCart(widget.product, quantity: numOfItems);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OrderDetailsScreen()),
    );
  }
}

class _StockBadge extends StatelessWidget {
  final String label;

  const _StockBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
