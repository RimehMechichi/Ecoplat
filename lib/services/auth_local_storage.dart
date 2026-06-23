import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/models/auth_response.dart';
import '../core/utils/logger.dart';

class AuthLocalStorage {
  static Future<void> saveUser(AuthResponse response) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", response.token);
    await prefs.setString("userEmail", response.userEmail);
    await prefs.setString("userName", response.userDisplayName);
    await prefs.setString("userNicename", response.userNicename);
    await prefs.setInt("userId", response.userId);

    await prefs.setBool("hasStore", response.hasStore);
    logger.d("AuthLocalStorage.saveUser -> token: ${response.token}, userId: ${response.userId}, hasStore: ${response.hasStore}");
  }

  static Future<void> saveLocationUser(double latt, double long) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble("latitude", latt);
    await prefs.setDouble("longitude", long);
  }

  static Future<Map<String, double>?> getLocationUser() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble("latitude");
    final long = prefs.getDouble("longitude");

    if (lat != null && long != null) {
      return {"latitude": lat, "longitude": long};
    }
    return null;
  }

  static Future<AuthResponse?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    final userName = prefs.getString("userName");
    final userId = prefs.getInt("userId");
    final hasStore = prefs.getBool("hasStore");
    logger.d("AuthLocalStorage.getUser -> token: $token, userName: $userName, userId: $userId, hasStore: $hasStore");
    // If a token exists, return a best-effort AuthResponse so the app can
    // attempt to refresh/enrich the user via `/wp/v2/users/me`.
    if (token != null) {
      return AuthResponse(
        token: token,
        userEmail: prefs.getString("userEmail") ?? "",
        userNicename: prefs.getString("userNicename") ?? "",
        userDisplayName: userName ?? prefs.getString("userEmail") ?? "",
        userId: userId ?? 0,
        hasStore: hasStore ?? false,
      );
    }
    return null;
  }

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<void> saveUserSpace(String space) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("userSpace", space);
  }

  static Future<String?> getUserSpace() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("userSpace");
  }
}