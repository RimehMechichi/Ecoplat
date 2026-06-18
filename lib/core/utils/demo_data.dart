

// List of restaurant names
final List<String> restaurantNames = [
  "Pelicana Chicken",
  "BHC Chicken",
  "Kyochon",
  "Chir Chir Fusion Chicken Factory",
  "Chayaa Mansri Fried Chicken",
];

// Map of restaurant images
final Map<String, String> restaurantImages = {
  "Pelicana Chicken": "assets/images/pelicana.jpg",
  "BHC Chicken": "assets/images/bhc.png",
  "Kyochon": "assets/images/kyochon.png",
  "Chir Chir Fusion Chicken Factory": "assets/images/chirchir.png",
  "Chayaa Mansri Fried Chicken": "assets/images/chayaa.png",
};

// Big images for carousel/gallery
List<String> demoBigImages = [
  "assets/images/Banner.png",
  "assets/images/Banner.png",

];

// Medium card data (for lists or highlights)
List<Map<String, dynamic>> demoMediumCardData = [
  {
    "name": "Pelicana Chicken",
    "image": "assets/images/pelicana.jpg",
    "location": "Nana, Bangkok",
    "rating": 9.0,
    "deliveryTime": 30,
  },
  {
    "name": "BHC Chicken",
    "image": "assets/images/bhc.png",
    "location": "Asoke, Bangkok",
    "rating": 8.8,
    "deliveryTime": 25,
  },
  {
    "name": "Kyochon",
    "image": "assets/images/kyochon.jpg",
    "location": "Chidlom, Bangkok",
    "rating": 8.5,
    "deliveryTime": 20,
  },
  {
    "name": "Chir Chir Fusion Chicken Factory",
    "image": "assets/images/chirchir.jpg",
    "location": "Thonglor, Bangkok",
    "rating": 9.2,
    "deliveryTime": 35,
  },
  {
    "name": "Chayaa Mansri Fried Chicken",
    "image": "assets/images/chayaa.png",
    "location": "Bangna, Bangkok",
    "rating": 8.7,
    "deliveryTime": 28,
  },
];

// Menu data for each restaurant
final Map<String, List<Map<String, dynamic>>> restaurantMenu = {
  "Pelicana Chicken": [
    {
      "name": "Spicy Fried Chicken",
      "foodType": "Fried Chicken",
      "price": 180,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
    {
      "name": "Garlic Fried Chicken",
      "foodType": "Fried Chicken",
      "price": 170,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
  ],
  "BHC Chicken": [
    {
      "name": "Cheese Fried Chicken",
      "foodType": "Fried Chicken",
      "price": 199,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
    {
      "name": "Soy Sauce Chicken",
      "foodType": "Fried Chicken",
      "price": 180,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
  ],
  "Kyochon": [
    {
      "name": "Honey Garlic Chicken",
      "foodType": "Fried Chicken",
      "price": 210,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
    {
      "name": "Red Spicy Chicken",
      "foodType": "Fried Chicken",
      "price": 220,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
  ],
  "Chir Chir Fusion Chicken Factory": [
    {
      "name": "Cheese Fondue Chicken",
      "foodType": "Fried Chicken",
      "price": 250,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
    {
      "name": "Sweet Chili Chicken",
      "foodType": "Fried Chicken",
      "price": 230,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
  ],
  "Chayaa Mansri Fried Chicken": [
    {
      "name": "Crispy Fried Chicken",
      "foodType": "Fried Chicken",
      "price": 160,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
    {
      "name": "Spicy Garlic Chicken",
      "foodType": "Fried Chicken",
      "price": 170,
      "priceRange": "\$ \$",
      "image":"assets/images/pelicana.jpg"
    },
  ],
};
