import '../../../../core/utils/parsing_helpers.dart';
import '../../../../core/utils/distance.dart';
import 'store_address.dart';
import 'store_rating.dart';
import 'store_timings.dart';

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
    final hasLogo = gravatar.isNotEmpty;
    return hasAddress && hasLogo;
  }

    double? get latitude => address.latitude;
  double? get longitude => address.longitude;
  bool get hasLocation => address.hasCoordinates;

  // 🆕 distance helper
  double? distanceFrom(double userLat, double userLon) {
    if (!hasLocation) return null;
    return DistanceUtils.calculateDistance(
      userLat, userLon,
      latitude!, longitude!,
    );
  }
}