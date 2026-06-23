




import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/cards/big/restaurant_info_big_card.dart';
import '../../../../components/search_textfield.dart';
import '../../../../core/providers/providers.dart';


import '../../../../core/constants/constants.dart';
import '../../products/views/details_screen.dart';

class StoresScreen extends ConsumerStatefulWidget {
  const StoresScreen({super.key});

  @override
  ConsumerState<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends ConsumerState<StoresScreen> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final storeState = ref.watch(storeControllerProvider);

    // Filtrer les restaurants selon la recherche
    final filteredStores = storeState.stores.where((store) {
      final name = store.storeName.isNotEmpty ? store.storeName : store.fullName;
      return name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Restaurants"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ListView(
            children: [
              if (storeState.isLoading && storeState.stores.isEmpty)
                const Center(child: CircularProgressIndicator()),

              if (!storeState.isLoading && storeState.stores.isEmpty)
                const Center(child: Text("Aucun restaurant disponible")),


              // Champ de recherche
              SearchTextField(
                hintText: "Rechercher un restaurant...",
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                onSubmitted: () {
                  debugPrint("Recherche validée: $_searchQuery");
                },
              ),
              const SizedBox(height: 16),

              // Liste filtrée
              Column(
                children: filteredStores.map((store) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(
                        defaultPadding, 0, defaultPadding, defaultPadding),
                    child: RestaurantInfoBigCard(
                      images: [store.banner],
                      name: store.storeName.isNotEmpty
                          ? store.storeName
                          : store.fullName,
                      adress: "${store.address.street1}, ${store.address.city}",
                      rating: store.rating.numericRating,
                      numOfRating: store.rating.count,
                      deliveryTime: 30,
                      foodType: const ["Various"],
                      press: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailsScreen(storeId: store.id),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
