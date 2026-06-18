import 'package:flutter_riverpod/legacy.dart';
import '../../../services/users_service.dart';
import '../state/user_profile_state.dart';

class UserProfileController extends StateNotifier<UserProfileState> {
  final UserService _userService;

  UserProfileController(this._userService) : super(const UserProfileState());

  Future<void> loadUser(int userId, String token) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _userService.getUser(userId, token);
      state = state.copyWith(isLoading: false, user: user);
    } catch (e) {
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
      final data = {
        'first_name': firstName,
        'last_name': lastName,
        'name': '$firstName $lastName',
      };

      final updatedUser = await _userService.updateUser(userId, data, token);
      state = state.copyWith(
        isLoading: false,
        user: updatedUser,
        successMessage: 'Profil mis à jour avec succès',
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}
