import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/cards/iteam_card.dart';
import '../../../../components/search_textfield.dart';
import '../../../../core/providers/providers.dart';
import '../../addToOrder/views/add_to_order_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProductsControllerProvider);
    final controller = ref.read(searchProductsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Rechercher'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SearchTextField(
                controller: _controller,
                hintText: "Rechercher un produit...",
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    controller.searchProducts(value);
                  }
                },
                onSubmitted: () {},
              ),
              const SizedBox(height: 15),

              Expanded(
                child: _controller.text.isEmpty
                    ? Center(
                        child: Image.asset(
                          "assets/images/search.png",
                          height: 150,
                        ),
                      )
                    : state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.errorMessage != null
                    ? Center(child: Text("Erreur: ${state.errorMessage}"))
                    : ListView.builder(
                        itemCount: state.products.length,
                        itemBuilder: (context, index) {
                          final product = state.products[index];
                          return ItemCard(
                            title: product.name,
                            description: product.shortDescription.isNotEmpty
                                ? product.cleanShortDescription
                                : "No description available",
                            image: product.images[0].src,
                            foodType: product.categories.isNotEmpty
                                ? product.categories.first.name
                                : "Various",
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
