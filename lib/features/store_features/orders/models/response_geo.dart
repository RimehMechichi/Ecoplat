class ResponseGeo {
  final double latitude;
  final double longitude;
  final String displayName;

  ResponseGeo({
    required this.latitude,
    required this.longitude,
    required this.displayName,
  });

  factory ResponseGeo.fromJson(Map<String, dynamic> json) {
    return ResponseGeo(
      latitude: double.parse(json['lat']),
      longitude: double.parse(json['lon']),
      displayName: json['display_name'] ?? '',
    );
  }
}
