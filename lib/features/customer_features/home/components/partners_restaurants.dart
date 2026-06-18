import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';
//import '../../../../components/cards/medium/restaurant_info_medium_card.dart';
import '../../stores/models/store.dart';

class PartnersRestaurants extends StatelessWidget {
  final List<Store> partners;
  const PartnersRestaurants({super.key, required this.partners});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          height: 254,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: partners.length,
            itemBuilder: (context, index) {
              final store = partners[index];

              return Padding(
                padding: EdgeInsets.only(
                  left: AppDimensions.paddingL,
                  right: (partners.length - 1) == index ? AppDimensions.paddingL : 0,
                ),
                child: RestaurantInfoMediumCard(
                  image: store.banner,
                  name: store.storeName,
                  location: store.address.city,
                  delivertTime: 25,
                  rating: 4.6,
                  press: () {
                    // Handle your onPress action here
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}