import 'package:flutter_riverpod/legacy.dart';
import '../../../services/users_service.dart';
import '../../../services/auth_service.dart';
import '../state/user_profile_state.dart';
import 'package:ecoplat/core/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfileController extends StateNotifier<UserProfileState> {
  final UserService _userService;
  final AuthService _authService;

  UserProfileController(this._userService, this._authService)
    : super(const UserProfileState());

  Future<void> loadUser(
    int userId,
    String token, {
    bool forceRefresh = false,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await _authService.getUserProfile(
        userId,
        token,
        forceRefresh: forceRefresh,
      );
      state = state.copyWith(user: user, isLoading: false, error: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clear() {
    state = const UserProfileState();
  }

  Future<void> updateUser({
    required int userId,
    required String token,
    required String firstName,
    required String lastName,
    double? latitude,
    double? longitude,
    String? phone,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      final Map<String, dynamic> data = {
        'first_name': firstName,
        'last_name': lastName,
        'name': '$firstName $lastName'.trim(),
      };

      // ✅ Include location if provided
      if (latitude != null && longitude != null) {
        data['meta'] = {
          'lat': latitude.toString(),
          'lng': longitude.toString(),
        };
      }

      // ✅ Include phone if provided
      if (phone != null && phone.isNotEmpty) {
        final meta = data['meta'] as Map<String, dynamic>? ?? {};
        meta['phone'] = phone;
        data['meta'] = meta;
      }

      final updatedUser = await _userService.updateUser(userId, data, token);

      // ✅ Also save location locally so it persists for map features
      if (latitude != null && longitude != null) {
        await _saveLocationLocally(latitude, longitude);
      }

      state = state.copyWith(
        isLoading: false,
        user: updatedUser,
        successMessage: 'Profil mis à jour avec succès',
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _saveLocationLocally(double lat, double lng) async {
    try {
      // Import this at the top of the file
      final prefs =
          await SharedPreferences.getInstance(); // add import if needed
      await prefs.setDouble('latitude', lat);
      await prefs.setDouble('longitude', lng);
    } catch (e) {
      logger.e('Failed to save location locally: $e');
    }
  }

  Future<void> updatePhone({
    required int userId,
    required String token,
    required String phone,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      final updatedUser = await _userService.updatePhone(userId, phone, token);
      state = state.copyWith(
        isLoading: false,
        user: updatedUser,
        successMessage: 'Numéro mis à jour avec succès',
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> changePassword({
    required int userId,
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      await _userService.changePassword(
        userId,
        currentPassword,
        newPassword,
        token,
      );
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Mot de passe changé avec succès',
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}
