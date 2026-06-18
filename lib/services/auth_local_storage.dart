import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/models/auth_response.dart';

class AuthLocalStorage {
  static Future<void> saveUser(AuthResponse response) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", response.token);
    await prefs.setString("userEmail", response.userEmail);
    await prefs.setString("userName", response.userDisplayName);
    await prefs.setInt("userId", response.userId);

    await prefs.setBool("hasStore", response.hasStore);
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
    if (token != null &&
        userName != null &&
        userId != null &&
        hasStore != null) {
      return AuthResponse(
        token: token,
        userEmail: prefs.getString("userEmail") ?? "",
        userNicename: prefs.getString("userNicename") ?? "",
        userDisplayName: userName,
        userId: userId,
        hasStore: hasStore,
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
