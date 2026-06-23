import 'package:ecoplat/core/providers/providers.dart';
import 'package:ecoplat/features/profile/state/manage_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class ManageProfileController extends StateNotifier<ManageProfileState> {
  ManageProfileController(this.ref) : super(const ManageProfileState());

  final Ref ref;

  Future<void> deleteAccount({
    required int userId,
    required String token,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await ref
          .read(authServiceProvider)
          .deleteAccount(userId: userId, token: token);

      state = const ManageProfileState();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
