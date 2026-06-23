class StoreAddress {
  final String street1;
  final String street2;
  final String city;
  final String zip;
  final String country;
  final String state;
  final double? latitude;
  final double? longitude;

  StoreAddress({
    required this.street1,
    required this.street2,
    required this.city,
    required this.zip,
    required this.country,
    required this.state,
    this.latitude,
    this.longitude,
  });

  factory StoreAddress.fromJson(dynamic json) {
    // Handle null, empty array, or non-Map values
    if (json == null || json is! Map<String, dynamic>) {
      return StoreAddress.empty();
    }

    return StoreAddress(
      street1: _parseString(json['street_1']),
      street2: _parseString(json['street_2']),
      city: _parseString(json['city']),
      zip: _parseString(json['zip']),
      country: _parseString(json['country']),
      state: _parseString(json['state']),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
    );
  }

  // Factory constructor for empty address
  factory StoreAddress.empty() {
    return StoreAddress(
      street1: '',
      street2: '',
      city: '',
      zip: '',
      country: '',
      state: '',
      latitude: null,
      longitude: null,
    );
  }

  static String _parseString(dynamic value) {
    if (value is String) return value;
    if (value != null) return value.toString();
    return '';
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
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

  bool get hasCoordinates => latitude != null && longitude != null;

  bool get hasAddress => street1.isNotEmpty || city.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'street_1': street1,
      'street_2': street2,
      'city': city,
      'zip': zip,
      'country': country,
      'state': state,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }
}