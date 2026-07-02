// lib/features/customer_features/home/views/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import '../../../../components/buttons/fitted_button.dart';
import '../../../store_features/products/models/product.dart';
import '../controller/categories_controller.dart';
import '../components/card_product.dart';
import '../components/category_carousel.dart';
import '../../products/state/product_state.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  int catIdActive = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final state = ref.read(productControllerProvider);
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent &&
        !state.isLoading &&
        state.hasMore) {
      ref.read(productControllerProvider.notifier).getProducts(loadMore: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stateAuth = ref.watch(signInControllerProvider);
    final productState = ref.watch(productControllerProvider);
    final productController = ref.read(productControllerProvider.notifier);
    final stateCategories = ref.watch(categoriesControllerProvider);

    final products = productState.products;
    final userName = stateAuth.authResponse?.userDisplayName ?? AppStrings.guest;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset('assets/images/logo.png', height: 32),
            Row(
              children: [
                Text(
                  userName,
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(width: AppDimensions.paddingS),
                const Icon(Icons.person, color: AppColors.textPrimary),
              ],
            ),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: SearchTextField(
              hintText: AppStrings.searchRestaurantHint,
              onChanged: (query) {
                if (query.isNotEmpty) {
                  ref.read(productControllerProvider.notifier)
                      .searchProducts(query: query);
                }
              },
            ),
          ),

          // Categories
          if (stateCategories.isLoading)
            const SizedBox(
              height: 35,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            )
          else if (stateCategories.errorMessage != null)
            SizedBox(
              height: 35,
              child: Center(
                child: Text(
                  '${AppStrings.error}: ${stateCategories.errorMessage}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 35,
              child: CategoryCarousel(
                categories: stateCategories.categories,
                onCategoryTap: (id) {
                  setState(() {
                    catIdActive = id;
                  });
                  if (id == 0) {
                    ref.read(productControllerProvider.notifier).getProducts();
                  }
                  ref.read(productControllerProvider.notifier)
                      .searchProducts(categoryId: id);
                },
                activeCategoryId: catIdActive,
              ),
            ),

          // Products
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${products.length} ${AppStrings.results}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      FittedButton(
                        text: AppStrings.reset,
                        isActive: true,
                        press: () {
                          ref.read(productControllerProvider.notifier)
                              .getProducts();
                          setState(() {
                            catIdActive = 0;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.paddingS),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: productController.refreshProducts,
                      child: _buildContent(productState, products),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ProductState productState, List<Product> products) {
    // Error state
    if (productState.error.isNotEmpty && products.isEmpty) {
      return ErrorStateWidget(
        message: productState.error,
        onRetry: () {
          ref.read(productControllerProvider.notifier).getProducts();
        },
        buttonText: AppStrings.retry,
      );
    }

    // Loading state
    if (productState.isLoading && products.isEmpty) {
      return const LoadingWidget(message: AppStrings.loadingProducts);
    }

    // Empty state
    if (products.isEmpty) {
      return EmptyStateWidget(
        title: AppStrings.noProductsFound,
        message: AppStrings.noProductsHomeMessage,
        icon: Icons.inventory_2_outlined,
        buttonText: AppStrings.reset,
        onButtonPressed: () {
          ref.read(productControllerProvider.notifier).getProducts();
          setState(() {
            catIdActive = 0;
          });
        },
      );
    }

    // Products list
    return ListView.builder(
      controller: _scrollController,
      itemCount: products.length + (productState.isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == products.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingL),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          );
        }
        final product = products[index];
        return ProductCard(product: product);
      },
    );
  }
}