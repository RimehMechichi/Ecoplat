// lib/features/customer_features/stores/models/store_timings.dart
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