import 'package:flutter_riverpod/legacy.dart';
import '../../../services/users_service.dart';
import '../state/user_profile_state.dart';
import 'package:ecoplat/core/utils/logger.dart';

class UserProfileController extends StateNotifier<UserProfileState> {
  final UserService _userService;

  UserProfileController(this._userService) : super(const UserProfileState());

  Future<void> loadUser(int userId, String token) async {
    if (!mounted) return; // ← add this
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _userService.getUser(userId, token);
      logger.d("✅ User loaded: ${user.fullName}, id=${user.id}");
      if (!mounted) return; // ← and this
      state = state.copyWith(isLoading: false, user: user);
    } catch (e) {
      logger.e("❌ Error loading user: $e");
      if (!mounted) return; // ← and this
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateUser({
    required int userId,
    required String token,
    required String firstName,
    required String lastName,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      final updatedUser = await _userService.updateUser(
        userId,
        {
          'first_name': firstName,
          'last_name': lastName,
          'name': '$firstName $lastName',
        },
        token,
      );
      state = state.copyWith(
        isLoading: false,
        user: updatedUser,
        successMessage: 'Profil mis à jour avec succès',
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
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
          userId, currentPassword, newPassword, token);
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