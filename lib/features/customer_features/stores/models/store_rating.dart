class StoreRating {
  final String rating;
  final int count;

  StoreRating({required this.rating, required this.count});

  factory StoreRating.fromJson(Map<String, dynamic> json) {
    return StoreRating(
      rating: _parseRating(json['rating']),
      count: _parseInt(json['count']),
    );
  }

  static String _parseRating(dynamic value) {
    if (value is String) return value;
    if (value is double) return value.toStringAsFixed(2);
    if (value is int) return value.toString();
    return '0.00';
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  double get numericRating => double.tryParse(rating) ?? 0.0;

  Map<String, dynamic> toJson() {
    return {'rating': rating, 'count': count};
  }
}