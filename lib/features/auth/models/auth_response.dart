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

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      userEmail: json['user_email'] ?? '',
      userNicename: json['user_nicename'] ?? '',
      userDisplayName: json['user_display_name'] ?? '',
      userId: json['user_id'] ?? 0,
      hasStore: json['has_store'] ?? false,
    );
  }

  factory AuthResponse.fromJsonGoogle(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      userEmail: json['email'] ?? '',
      userNicename: json['displayName'] ?? '',
      userDisplayName: json['displayName'] ?? '',
      userId: json['user_id'] ?? 0,
      hasStore: json['has_store'] ?? false,
    );
  }
}
