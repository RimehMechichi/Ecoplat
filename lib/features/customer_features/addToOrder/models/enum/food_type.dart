import 'package:flutter/material.dart';

enum FoodType {
  american('American', Icons.fastfood),
  chinese('Chinese', Icons.ramen_dining),
  deshi('Deshi food', Icons.restaurant),
  italian('Italian', Icons.local_pizza),
  japanese('Japanese', Icons.restaurant_menu),
  mexican('Mexican', Icons.restaurant),
  indian('Indian', Icons.restaurant),
  french('French', Icons.bakery_dining),
  mediterranean('Mediterranean', Icons.grass),
  thai('Thai', Icons.spa),
  vietnamese('Vietnamese', Icons.local_florist),
  korean('Korean', Icons.kitchen),
  spanish('Spanish', Icons.tapas),
  german('German', Icons.sports_bar),
  turkish('Turkish', Icons.kebab_dining),
  greek('Greek', Icons.wine_bar),
  lebanese('Lebanese', Icons.restaurant),
  moroccan('Moroccan', Icons.restaurant),
  african('African', Icons.forest),
  asian('Asian', Icons.park),
  european('European', Icons.museum),
  latinAmerican('Latin American', Icons.restaurant),
  seafood('Seafood', Icons.set_meal),
  vegetarian('Vegetarian', Icons.eco),
  vegan('Vegan', Icons.eco),
  glutenFree('Gluten Free', Icons.grain),
  healthy('Healthy', Icons.fitness_center),
  dessert('Dessert', Icons.cake),
  breakfast('Breakfast', Icons.free_breakfast),
  lunch('Lunch', Icons.lunch_dining),
  dinner('Dinner', Icons.dinner_dining),
  fastFood('Fast Food', Icons.fastfood),
  streetFood('Street Food', Icons.car_rental),
  fineDining('Fine Dining', Icons.room_service),
  cafe('Cafe', Icons.coffee),
  bakery('Bakery', Icons.bakery_dining),
  bar('Bar', Icons.local_bar),
  pub('Pub', Icons.sports_bar),
  wineBar('Wine Bar', Icons.wine_bar),
  cocktailBar('Cocktail Bar', Icons.local_drink),
  various('Various', Icons.menu_book),
  unknown('Unknown', Icons.help_outline);

  final String label;
  final IconData icon;

  const FoodType(this.label, this.icon);

  static FoodType fromString(String value) {
    return FoodType.values.firstWhere(
      (type) => type.label.toLowerCase() == value.toLowerCase(),
      orElse: () => FoodType.unknown,
    );
  }

  static List<FoodType> fromStringList(List<String> values) {
    return values.map((value) => fromString(value)).toList();
  }

  static List<String> toStringList(List<FoodType> types) {
    return types.map((type) => type.label).toList();
  }

  String get localizedName {
    switch (this) {
      case FoodType.american:
        return 'Américain';
      case FoodType.chinese:
        return 'Chinois';
      case FoodType.deshi:
        return 'Deshi';
      case FoodType.italian:
        return 'Italien';
      case FoodType.japanese:
        return 'Japonais';
      case FoodType.mexican:
        return 'Mexicain';
      case FoodType.indian:
        return 'Indien';
      case FoodType.french:
        return 'Français';
      case FoodType.mediterranean:
        return 'Méditerranéen';
      case FoodType.thai:
        return 'Thaïlandais';
      case FoodType.vietnamese:
        return 'Vietnamien';
      case FoodType.korean:
        return 'Coréen';
      case FoodType.spanish:
        return 'Espagnol';
      case FoodType.german:
        return 'Allemand';
      case FoodType.turkish:
        return 'Turc';
      case FoodType.greek:
        return 'Grec';
      case FoodType.lebanese:
        return 'Libanais';
      case FoodType.moroccan:
        return 'Marocain';
      case FoodType.african:
        return 'Africain';
      case FoodType.asian:
        return 'Asiatique';
      case FoodType.european:
        return 'Européen';
      case FoodType.latinAmerican:
        return 'Latino-américain';
      case FoodType.seafood:
        return 'Fruits de mer';
      case FoodType.vegetarian:
        return 'Végétarien';
      case FoodType.vegan:
        return 'Végétalien';
      case FoodType.glutenFree:
        return 'Sans gluten';
      case FoodType.healthy:
        return 'Sain';
      case FoodType.dessert:
        return 'Dessert';
      case FoodType.breakfast:
        return 'Petit-déjeuner';
      case FoodType.lunch:
        return 'Déjeuner';
      case FoodType.dinner:
        return 'Dîner';
      case FoodType.fastFood:
        return 'Fast-food';
      case FoodType.streetFood:
        return 'Cuisine de rue';
      case FoodType.fineDining:
        return 'Gastronomique';
      case FoodType.cafe:
        return 'Café';
      case FoodType.bakery:
        return 'Boulangerie';
      case FoodType.bar:
        return 'Bar';
      case FoodType.pub:
        return 'Pub';
      case FoodType.wineBar:
        return 'Bar à vin';
      case FoodType.cocktailBar:
        return 'Bar à cocktails';
      case FoodType.various:
        return 'Varié';
      case FoodType.unknown:
        return 'Inconnu';
    }
  }

  String get emoji {
    switch (this) {
      case FoodType.american:
        return '🇺🇸';
      case FoodType.chinese:
        return '🇨🇳';
      case FoodType.deshi:
        return '🍛';
      case FoodType.italian:
        return '🇮🇹';
      case FoodType.japanese:
        return '🇯🇵';
      case FoodType.mexican:
        return '🇲🇽';
      case FoodType.indian:
        return '🇮🇳';
      case FoodType.french:
        return '🇫🇷';
      case FoodType.mediterranean:
        return '🌊';
      case FoodType.thai:
        return '🇹🇭';
      case FoodType.vietnamese:
        return '🇻🇳';
      case FoodType.korean:
        return '🇰🇷';
      case FoodType.spanish:
        return '🇪🇸';
      case FoodType.german:
        return '🇩🇪';
      case FoodType.turkish:
        return '🇹🇷';
      case FoodType.greek:
        return '🇬🇷';
      case FoodType.lebanese:
        return '🇱🇧';
      case FoodType.moroccan:
        return '🇲🇦';
      case FoodType.african:
        return '🌍';
      case FoodType.asian:
        return '🌏';
      case FoodType.european:
        return '🌍';
      case FoodType.latinAmerican:
        return '🌎';
      case FoodType.seafood:
        return '🦞';
      case FoodType.vegetarian:
        return '🥬';
      case FoodType.vegan:
        return '🌱';
      case FoodType.glutenFree:
        return '🌾';
      case FoodType.healthy:
        return '💪';
      case FoodType.dessert:
        return '🍰';
      case FoodType.breakfast:
        return '🍳';
      case FoodType.lunch:
        return '🥗';
      case FoodType.dinner:
        return '🍽️';
      case FoodType.fastFood:
        return '🍔';
      case FoodType.streetFood:
        return '🌮';
      case FoodType.fineDining:
        return '🍷';
      case FoodType.cafe:
        return '☕';
      case FoodType.bakery:
        return '🥖';
      case FoodType.bar:
        return '🍺';
      case FoodType.pub:
        return '🍻';
      case FoodType.wineBar:
        return '🍷';
      case FoodType.cocktailBar:
        return '🍸';
      case FoodType.various:
        return '📚';
      case FoodType.unknown:
        return '❓';
    }
  }
}