import 'package:ecoplat/features/customer_features/stores/models/store.dart';

import 'category.dart';

class Product {
  final int id;
  final String name;
  final String price;
  final String regularPrice;
  final String? salePrice;
  final bool onSale;
  final bool purchasable;
  final String description;
  final String shortDescription;
  final List<ProductImage> images;
  final List<Category> categories;
  final String stockStatus;
  final Store store;
  final String priceHtml;
  final String status;

  // Stock management fields
  final bool manageStock;
  final int? stockQuantity;
  final String backorders;
  final int? lowStockAmount;
  final bool soldIndividually;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.regularPrice,
    this.salePrice,
    required this.onSale,
    required this.purchasable,
    required this.description,
    required this.shortDescription,
    required this.images,
    required this.categories,
    required this.stockStatus,
    required this.store,
    required this.priceHtml,
    required this.status,
    required this.manageStock,
    this.stockQuantity,
    required this.backorders,
    this.lowStockAmount,
    required this.soldIndividually,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      price: json['price'] ?? '0',
      regularPrice: json['regular_price'] ?? '0',
      salePrice: json['sale_price'],
      onSale: json['on_sale'] ?? false,
      purchasable: json['purchasable'] ?? false,
      description: json['description'] ?? '',
      shortDescription: json['short_description'] ?? '',
      images:
          (json['images'] as List<dynamic>?)
              ?.map((image) => ProductImage.fromJson(image))
              .toList() ??
          [],
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((category) => Category.fromJson(category))
              .toList() ??
          [],
      stockStatus: json['stock_status'] ?? 'instock',
      store: Store.fromJson(json['store'] ?? {}),
      priceHtml: json['price_html'] ?? '',
      status: json['status'] ?? 'publish',
      manageStock: json['manage_stock'] ?? false,
      stockQuantity: json['stock_quantity'] != null
          ? (json['stock_quantity'] is int
                ? json['stock_quantity']
                : int.tryParse(json['stock_quantity'].toString()))
          : null,
      backorders: json['backorders'] ?? 'no',
      lowStockAmount: json['low_stock_amount'] != null
          ? (json['low_stock_amount'] is int
                ? json['low_stock_amount']
                : int.tryParse(json['low_stock_amount'].toString()))
          : null,
      soldIndividually: json['sold_individually'] ?? false,
    );
  }

  // Helper getter to display price
  String get displayPrice {
    return onSale && salePrice != null && salePrice!.isNotEmpty
        ? salePrice!
        : price;
  }

  bool get hasTrackedStock => manageStock;

  int? get availableQuantity => manageStock ? (stockQuantity ?? 0) : null;

  bool get isOutOfStock {
    if (stockStatus == 'outofstock') return true;
    if (manageStock && (stockQuantity ?? 0) <= 0) return true;
    return false;
  }

  bool get hasLimitedQuantity => manageStock && availableQuantity != null;

  bool canAddQuantity(int quantity) {
    if (isOutOfStock || !purchasable) return false;
    if (!manageStock) return true;
    return quantity > 0 && quantity <= (stockQuantity ?? 0);
  }

  String get stockLabel {
    if (isOutOfStock) return 'Rupture de stock';
    if (manageStock) return 'Stock: ${stockQuantity ?? 0}';
    return 'En stock';
  }

  // Check if product is available
  bool get isAvailable =>
      !isOutOfStock && stockStatus == 'instock' && purchasable;

  // Get first image URL for easy access
  String get firstImageUrl => images.isNotEmpty ? images.first.src : '';

  // Get main category name
  String get mainCategoryName =>
      categories.isNotEmpty ? categories.first.name : 'Uncategorized';

  // Get clean short description without HTML tags
  String get cleanShortDescription {
    return shortDescription.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
  }

  String get cleanDescription {
    return description.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
  }

  // Calculate discount percentage
  double? get discountPercentage {
    if (onSale && salePrice != null && regularPrice.isNotEmpty) {
      final regular = double.tryParse(regularPrice);
      final sale = double.tryParse(salePrice!);
      if (regular != null && sale != null && regular > 0) {
        return ((regular - sale) / regular) * 100;
      }
    }
    return null;
  }
}

class ProductImage {
  final int id;
  final String src;
  final String name;
  final String alt;

  ProductImage({
    required this.id,
    required this.src,
    required this.name,
    required this.alt,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: json['id'] ?? 0,
      src: json['src'] ?? '',
      name: json['name'] ?? '',
      alt: json['alt'] ?? '',
    );
  }
}
