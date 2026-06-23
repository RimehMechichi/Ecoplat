class AuthResponse {
  final String token;
  final String userEmail;
  final String userNicename;
  final String userDisplayName;
  final int userId;
  final bool hasStore;

  AuthResponse({
    required this.token,
    required this.userEmail,
    required this.userNicename,
    required this.userDisplayName,
    required this.userId,
    required this.hasStore,
  });

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) {
      final normalized = value.toLowerCase();
      return normalized == 'true' || normalized == '1';
    }
    if (value is num) return value != 0;
    return false;
  }

  // ✅ From JSON - for regular login (JWT response)
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // The JWT endpoint only returns token and user info
    return AuthResponse(
      token: json['token'] ?? '',
      userEmail: json['user_email'] ?? '',
      userNicename: json['user_nicename'] ?? json['user_login'] ?? '',
      userDisplayName: json['user_display_name'] ?? json['display_name'] ?? '',
      userId: _parseInt(json['user_id'] ?? json['id'] ?? json['sub'] ?? 0),
      hasStore: _parseBool(json['hasStore'] ?? json['has_store'] ?? false),
    );
  }

  // ✅ From JSON - for Google/Apple social login
  factory AuthResponse.fromJsonGoogle(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? json['access_token'] ?? '',
      userEmail: json['user_email'] ?? json['email'] ?? '',
      userNicename: json['user_nicename'] ?? json['nicename'] ?? json['user_login'] ?? '',
      userDisplayName: json['user_display_name'] ?? json['display_name'] ?? json['name'] ?? '',
      userId: _parseInt(json['user_id'] ?? json['id'] ?? json['sub'] ?? 0),
      hasStore: _parseBool(json['hasStore'] ?? json['has_store'] ?? false),
    );
  }

  // ✅ From User Info - for enriching auth response with /wp/v2/users/me data
  factory AuthResponse.fromUserInfo(Map<String, dynamic> userData, String token, bool hasStore) {
    final userId = _parseInt(userData['id'] ?? userData['user_id'] ?? userData['sub'] ?? 0);
    final email = userData['email'] ?? '';
    final name = userData['name'] ?? userData['display_name'] ?? '';
    final nicename = userData['slug'] ?? userData['nicename'] ?? '';
    
    return AuthResponse(
      token: token,
      userEmail: email,
      userNicename: nicename,
      userDisplayName: name,
      userId: userId,
      hasStore: hasStore,
    );
  }

  // ✅ CopyWith method
  AuthResponse copyWith({
    String? token,
    String? userEmail,
    String? userNicename,
    String? userDisplayName,
    int? userId,
    bool? hasStore,
  }) {
    return AuthResponse(
      token: token ?? this.token,
      userEmail: userEmail ?? this.userEmail,
      userNicename: userNicename ?? this.userNicename,
      userDisplayName: userDisplayName ?? this.userDisplayName,
      userId: userId ?? this.userId,
      hasStore: hasStore ?? this.hasStore,
    );
  }

  // ✅ To JSON
  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'user_email': userEmail,
      'user_nicename': userNicename,
      'user_display_name': userDisplayName,
      'user_id': userId,
      'hasStore': hasStore,
    };
  }

  @override
  String toString() {
    return 'AuthResponse(userId: $userId, hasStore: $hasStore, userEmail: $userEmail)';
  }
}