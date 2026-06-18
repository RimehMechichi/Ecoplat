class Category {
  final int id;
  final String name;
  final String slug;
  final int parent;
  final String description;
  final String display;
  final CategoryImage? image;
  final int menuOrder;
  final int count;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.parent,
    required this.description,
    required this.display,
    this.image,
    required this.menuOrder,
    required this.count,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      parent: json['parent'] ?? 0,
      description: json['description'] ?? '',
      display: json['display'] ?? 'default',
      image: json['image'] != null ? CategoryImage.fromJson(json['image']) : null,
      menuOrder: json['menu_order'] ?? 0,
      count: json['count'] ?? 0,
    );
  }

  // Helper to check if it's a main category (no parent)
  bool get isMainCategory => parent == 0;

  // Get image URL with fallback
  String get imageUrl => image?.src ?? '';
}

class CategoryImage {
  final int id;
  final String src;
  final String name;
  final String alt;

  CategoryImage({
    required this.id,
    required this.src,
    required this.name,
    required this.alt,
  });

  factory CategoryImage.fromJson(Map<String, dynamic> json) {
    return CategoryImage(
      id: json['id'] ?? 0,
      src: json['src'] ?? '',
      name: json['name'] ?? '',
      alt: json['alt'] ?? '',
    );
  }
}