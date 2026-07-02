// lib/features/customer_features/search/views/search_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/cards/iteam_card.dart';
import '../../../../components/search_textfield.dart';
import '../../../../core/core.dart';
import '../../addToOrder/views/add_to_order_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProductsControllerProvider);
    final controller = ref.read(searchProductsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.search,
          style: AppTextStyles.headline6,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingS),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SearchTextField(
                controller: _controller,
                hintText: AppStrings.searchProductHint,
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    controller.searchProducts(value);
                  }
                },
                onSubmitted: () {},
              ),
              const SizedBox(height: AppDimensions.paddingL),

              Expanded(
                child: _controller.text.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              "assets/images/search.png",
                              height: 150,
                            ),
                            const SizedBox(height: AppDimensions.paddingL),
                            Text(
                              AppStrings.searchForProducts,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : state.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          )
                        : state.errorMessage != null
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      size: 48,
                                      color: AppColors.error,
                                    ),
                                    const SizedBox(height: AppDimensions.paddingM),
                                    Text(
                                      '${AppStrings.error}: ${state.errorMessage}',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.error,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: AppDimensions.paddingM),
                                    ElevatedButton(
                                      onPressed: () {
                                        if (_controller.text.isNotEmpty) {
                                          controller.searchProducts(
                                            _controller.text,
                                          );
                                        }
                                      },
                                      child: Text(AppStrings.retry),
                                    ),
                                  ],
                                ),
                              )
                            : state.products.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.search_off_outlined,
                                          size: 48,
                                          color: AppColors.textSecondary,
                                        ),
                                        const SizedBox(height: AppDimensions.paddingM),
                                        Text(
                                          AppStrings.noSearchResults,
                                          style: AppTextStyles.headline6,
                                        ),
                                        const SizedBox(height: AppDimensions.paddingS),
                                        Text(
                                          AppStrings.noSearchResultsMessage,
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: state.products.length,
                                    itemBuilder: (context, index) {
                                      final product = state.products[index];
                                      return ItemCard(
                                        title: product.name,
                                        description: product.shortDescription.isNotEmpty
                                            ? product.cleanShortDescription
                                            : AppStrings.noDescription,
                                        image: product.images.isNotEmpty
                                            ? product.images[0].src
                                            : '',
                                        foodType: product.categories.isNotEmpty
                                            ? product.categories.first.name
                                            : AppStrings.uncategorized,
                                        price: product.salePrice,
                                        oldPrice: product.regularPrice,
                                        press: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  AddToOrderScreen(product: product),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}