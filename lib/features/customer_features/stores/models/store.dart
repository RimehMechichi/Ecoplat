import '../../../../core/utils/parsing_helpers.dart';

class Store {
  final int id;
  final String storeName;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final bool showEmail;
  final StoreAddress address;
  final String banner;
  final String gravatar;
  final String shopUrl;
  final bool featured;
  final StoreRating rating;
  final bool enabled;
  final bool trusted;
  final StoreTimings storeOpenClose;

  Store({
    required this.id,
    required this.storeName,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.showEmail,
    required this.address,
    required this.banner,
    required this.gravatar,
    required this.shopUrl,
    required this.featured,
    required this.rating,
    required this.enabled,
    required this.trusted,
    required this.storeOpenClose,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: ParsingHelpers.parseInt(json['id']),
      storeName: ParsingHelpers.parseString(json['store_name']),
      firstName: ParsingHelpers.parseString(json['first_name']),
      lastName: ParsingHelpers.parseString(json['last_name']),
      email: ParsingHelpers.parseString(json['email']),
      phone: ParsingHelpers.parseString(json['phone']),
      showEmail: json['show_email'] == true,
      address: StoreAddress.fromJson(ParsingHelpers.parseMap(json['address'])),
      banner: ParsingHelpers.parseString(json['banner']),
      gravatar: ParsingHelpers.parseString(json['gravatar']),
      shopUrl: ParsingHelpers.parseString(json['shop_url']),
      featured: json['featured'] == true,
      rating: StoreRating.fromJson(ParsingHelpers.parseMap(json['rating'])),
      enabled: json['enabled'] == true,
      trusted: json['trusted'] == true,
      storeOpenClose: StoreTimings.fromJson(
        ParsingHelpers.parseMap(json['store_open_close']),
      ),
    );
  }
  String get fullName => '$firstName $lastName';

  // Helper getter to check if store is open
  bool get isOpen => storeOpenClose.enabled;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_name': storeName,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'show_email': showEmail,
      'address': address.toJson(),
      'banner': banner,
      'gravatar': gravatar,
      'shop_url': shopUrl,
      'featured': featured,
      'rating': rating.toJson(),
      'enabled': enabled,
      'trusted': trusted,
      'store_open_close': storeOpenClose.toJson(),
    };
  }

  bool checkCompleteProfileStore() {
    final hasAddress = address.fullAddress.isNotEmpty;
    final hasLogo = gravatar.isNotEmpty; // or banner.isNotEmpty

    return hasAddress && hasLogo;
  }
}

class StoreAddress {
  final String street1;
  final String street2;
  final String city;
  final String zip;
  final String country;
  final String state;

  StoreAddress({
    required this.street1,
    required this.street2,
    required this.city,
    required this.zip,
    required this.country,
    required this.state,
  });

  factory StoreAddress.fromJson(Map<String, dynamic> json) {
    return StoreAddress(
      street1: _parseString(json['street_1']),
      street2: _parseString(json['street_2']),
      city: _parseString(json['city']),
      zip: _parseString(json['zip']),
      country: _parseString(json['country']),
      state: _parseString(json['state']),
    );
  }

  static String _parseString(dynamic value) {
    if (value is String) return value;
    if (value != null) return value.toString();
    return '';
  }

  String get fullAddress {
    final parts = [
      street1,
      street2,
      city,
      state,
      zip,
      country,
    ].where((part) => part.isNotEmpty).toList();
    return parts.join(', ');
  }

  Map<String, dynamic> toJson() {
    return {
      'street_1': street1,
      'street_2': street2,
      'city': city,
      'zip': zip,
      'country': country,
      'state': state,
    };
  }
}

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

class StoreTimings {
  final bool enabled;
  final Map<String, dynamic> time;
  final String openNotice;
  final String closeNotice;

  StoreTimings({
    required this.enabled,
    required this.time,
    required this.openNotice,
    required this.closeNotice,
  });

  factory StoreTimings.fromJson(Map<String, dynamic> json) {
    return StoreTimings(
      enabled: json['enabled'] == true,
      time: _parseTime(json['time']),
      openNotice: _parseString(json['open_notice']),
      closeNotice: _parseString(json['close_notice']),
    );
  }

  static Map<String, dynamic> _parseTime(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is List) return {};
    return {};
  }

  static String _parseString(dynamic value) {
    if (value is String) return value;
    if (value != null) return value.toString();
    return '';
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'time': time,
      'open_notice': openNotice,
      'close_notice': closeNotice,
    };
  }
}
