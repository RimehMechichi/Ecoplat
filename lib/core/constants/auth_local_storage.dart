import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'app_constants.dart';
import '../utils/logger.dart';

class AuthLocalStorage {

  // ── Token ──────────────────────────────────────────────────────────────────

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
    logger.d('AuthLocalStorage.saveToken → ${token.substring(0, 10)}…');
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    logger.d('AuthLocalStorage.getToken → ${token == null ? "null" : "${token.substring(0, 10)}…"}');
    return token;
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    logger.d('AuthLocalStorage.clearToken → cleared');
  }

  // ── User space (customer / vendor) ───────────────────────────────────────

  static Future<void> saveUserSpace(String space) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userTypeKey, space);
  }

  static Future<String?> getUserSpace() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.userTypeKey);
  }

  // ── Store ID ──────────────────────────────────────────────────────────────

  static Future<void> saveStoreId(String storeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('store_id', storeId);
    logger.d('AuthLocalStorage.saveStoreId → $storeId');
  }

  static Future<String?> getStoreId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('store_id');
  }

  // ── User data helpers ──────────────────────────────────────────────────────

  static Future<void> saveUserDisplayName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_display_name', name);
    logger.d('AuthLocalStorage.saveUserDisplayName → $name');
  }

  static Future<String?> getUserDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_display_name');
  }

  static Future<void> saveUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    logger.d('AuthLocalStorage.saveUserEmail → $email');
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }

  static Future<void> saveUserFirstName(String firstName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_first_name', firstName);
  }

  static Future<String?> getUserFirstName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_first_name');
  }

  static Future<void> saveUserLastName(String lastName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_last_name', lastName);
  }

  static Future<String?> getUserLastName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_last_name');
  }

  static Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', userId);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_id');
  }

  static Future<void> saveUserPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_phone', phone);
  }

  static Future<String?> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_phone');
  }

  static Future<Map<String, dynamic>?> getFullUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('user_id');
    if (id == null) return null;
    
    return {
      'id': id,
      'displayName': prefs.getString('user_display_name') ?? '',
      'email': prefs.getString('user_email') ?? '',
      'firstName': prefs.getString('user_first_name') ?? '',
      'lastName': prefs.getString('user_last_name') ?? '',
      'phone': prefs.getString('user_phone') ?? '',
    };
  }

  static Future<void> saveRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remember_me', value);
  }

  static Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('remember_me') ?? false;
  }

  static Future<void> saveCredentials(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_email', email);
    await prefs.setString('saved_password', password);
  }

  static Future<Map<String, String?>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'email': prefs.getString('saved_email'),
      'password': prefs.getString('saved_password'),
    };
  }

  static Future<void> clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_email');
    await prefs.remove('saved_password');
    await prefs.remove('remember_me');
  } 

  // ── Location ──────────────────────────────────────────────────────────────

  static Future<void> saveLocationUser(double lat, double lng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('latitude', lat);
    await prefs.setDouble('longitude', lng);
  }

  static Future<Map<String, double>?> getLocationUser() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('latitude');
    final lng = prefs.getDouble('longitude');
    if (lat != null && lng != null) {
      return {'latitude': lat, 'longitude': lng};
    }
    return null;
  }

  // ── Full clear (logout) ────────────────────────────────────────────────────

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userTypeKey);
    await prefs.remove('user_id');
    await prefs.remove('user_display_name');
    await prefs.remove('user_email');
    await prefs.remove('user_first_name');
    await prefs.remove('user_last_name');
    await prefs.remove('user_phone');
    await prefs.remove('user_latitude');
    await prefs.remove('user_longitude');
    await prefs.remove('user_username');
    await prefs.remove('store_id');

    // ✅ Only clear saved credentials if remember me is OFF
    final rememberMe = prefs.getBool('remember_me') ?? false;
    if (!rememberMe) {
      await prefs.remove('saved_email');
      await prefs.remove('saved_password');
    }

    logger.d('AuthLocalStorage.clearUser → all user data cleared');
  }
}