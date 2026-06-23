import 'package:ecoplat/components/app_cached_image.dart';
import 'package:ecoplat/components/category_tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/providers.dart';
import '../../../store_features/products/models/product.dart';
import '../../../../core/constants/constants.dart';

import '../../orderDetails/views/order_details_screen.dart';

class AddToOrderScreen extends ConsumerStatefulWidget {
  final Product product;
  const AddToOrderScreen({super.key, required this.product});

  @override
  ConsumerState<AddToOrderScreen> createState() => _AddToOrderScrreenState();
}

class _AddToOrderScrreenState extends ConsumerState<AddToOrderScreen> {
  int numOfItems = 1;
  num get totalAmount {
    final price = double.tryParse(widget.product.salePrice ?? "0") ?? 0;
    return price * numOfItems;
  }

  @override
  Widget build(BuildContext context) {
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
  
  
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1.33,
                    child: AppCachedImage(
                      imageUrl: widget.product.images.first.src,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(height: defaultPadding),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                    ),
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

                        ...List.generate(widget.product.categories.length, (
                          index,
                        ) {
                          final category = widget.product.categories[index];
                          return Row(
                            children: [CategoryTag(name: category.name)],
                          );
                        }),
                        Align(
                          alignment: Alignment.topCenter,
                          child: Row(
                            children: [
                              Text(
                                "${widget.product.regularPrice} DT",
                                style: Theme.of(context).textTheme.labelLarge!
                                    .copyWith(
                                      color: Colors.red,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: Colors.red,
                                    ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                "${widget.product.salePrice} DT",
                                style: Theme.of(context).textTheme.labelLarge!
                                    .copyWith(color: primaryColor),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Description",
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
            // Quantity selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 40,
                  width: 40,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        if (numOfItems > 1) {
                          numOfItems--;
                        }
                      });
                    },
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
                    numOfItems.toString().padLeft(2, "0"),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                SizedBox(
                  height: 40,
                  width: 40,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        numOfItems++;
                      });
                    },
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
            // Add to Order button
            ElevatedButton(
              onPressed: () {
                if (widget.product.stockStatus != "outofstock") {
                  ref
                      .read(cartControllerProvider.notifier)
                      .addToCart(widget.product, quantity: numOfItems);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OrderDetailsScreen(),
                    ),
                  );
                }
              },
              child: Text(
                widget.product.stockStatus == "outofstock"
                    ? "Rupture de stock"
                    : "Ajouter à la Commande  ${totalAmount.toStringAsFixed(2)} DT",
              ),
            ),
          ],
        ),
      ),
   
   
    );
  }
}
