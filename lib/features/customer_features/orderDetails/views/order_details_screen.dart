import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/customer_features/booking/booking_screen.dart';
import 'package:ecoplat/features/Welcome_main/client_nav_bar.dart';
import '../components/order_item_card.dart';
import '../components/price_row.dart';
import '../components/total_price.dart';

class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartControllerProvider);
    final cartController = ref.read(cartControllerProvider.notifier);
    final userId = ref.read(signInControllerProvider).authResponse?.userId;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.yourCart,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
      ),
      body: cartState.items.isEmpty
          ? EmptyStateWidget(
              title: AppStrings.cartEmpty,
              message: AppStrings.cartEmptyMessage,
              icon: Icons.shopping_cart_outlined,
              buttonText: AppStrings.browseProducts,
              onButtonPressed: () {
                ref.read(navIndexProvider.notifier).state = 0;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const MainScreen()),
                );
              },
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppDimensions.paddingL),

                  // Cart items
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cartState.items.length,
                    itemBuilder: (context, index) {
                      final item = cartState.items[index];
                      final product = item.product;

                      return OrderedItemCard(
                        numOfItem: item.quantity,
                        title: product.name,
                        imageProduct: product.images.isNotEmpty
                            ? product.images.first.src
                            : '',
                        price: item.totalPrice,
                        onIncrease: () => cartController.updateQuantity(
                          product.id,
                          item.quantity + 1,
                        ),
                        onDecrease: () => cartController.updateQuantity(
                          product.id,
                          item.quantity - 1,
                        ),
                        onDelete: () => cartController.removeFromCart(product.id),
                      );
                    },
                  ),

                  const SizedBox(height: AppDimensions.paddingXL),

                  // Price breakdown
                  PriceRow(
                    text: AppStrings.subtotal,
                    price: cartState.totalAmount,
                  ),
                  const SizedBox(height: AppDimensions.paddingS),

                  PriceRow(
                    text: AppStrings.tax,
                    price: 0.0,
                  ),
                  const Divider(),
                  const SizedBox(height: AppDimensions.paddingS),

                  TotalPrice(price: cartState.totalAmount),
                  const SizedBox(height: AppDimensions.paddingXL),

                  // Booking button
                  CustomButton(
                    text: AppStrings.bookNow,
                    onPressed: () {
                      if (userId != null && userId > 0) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BookingFormScreen(),
                          ),
                        );
                      } else {
                        ref.read(navIndexProvider.notifier).state = 4;
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MainScreen(),
                          ),
                        );
                      }
                    },
                    icon: Icons.book_online,
                  ),

                  const SizedBox(height: AppDimensions.paddingM),

                  // Continue shopping
                  Align(
                    alignment: Alignment.center,
                    child: TextButton(
                      onPressed: () {
                        ref.read(navIndexProvider.notifier).state = 0;
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MainScreen(),
                          ),
                        );
                      },
                      child: Text(
                        AppStrings.continueShopping,
                        style: AppTextStyles.link,
                      ),
                    ),
                  ),

                  const SizedBox(height: AppDimensions.paddingXXL),
                ],
              ),
            ),
    );
  }
}