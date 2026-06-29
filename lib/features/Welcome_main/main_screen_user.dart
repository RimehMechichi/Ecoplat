import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';

import './client_nav_bar.dart';
import 'package:ecoplat/features/Welcome_main/welcome_screen.dart';
import 'package:ecoplat/features/auth/views/sign_in_screen.dart';
import 'package:ecoplat/features/localisation/views/location_permession_screen.dart';
import 'package:ecoplat/features/store_features/profile/views/complete_store_profile.dart';
import 'package:ecoplat/features/store_features/tab_navigator.dart';
import 'package:ecoplat/core/constants/auth_local_storage.dart';

class AppRouter extends ConsumerStatefulWidget {
  const AppRouter({super.key});

  @override
  ConsumerState<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends ConsumerState<AppRouter> {
  // Location check runs once
  bool? _hasLocation;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final location = await AuthLocalStorage.getLocationUser();
    if (mounted) setState(() => _hasLocation = location != null);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signInControllerProvider);

    // ── Still restoring session ──────────────────────────────────────────────
    if (state.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      );
    }

    // ── Authenticated ────────────────────────────────────────────────────────
    if (state.authResponse != null) {
      final response = state.authResponse!;

      // ── Vendor / store owner ─────────────────────────────────────────────
      if (response.hasStore) {
        final profileCompleted = ref.read(profileCompletedProvider);
        if (!profileCompleted) {
          logger.d('🏪 Vendor → profile incomplete → CompleteStoreProfile');
          return const CompleteStoreProfile();
        }
        logger.d('🏪 Vendor → TabNavigatorStore');
        return const TabNavigatorStore();
      }

      // ── Customer ─────────────────────────────────────────────────────────
      logger.d('👤 Customer → checking location');

      // Wait for location check to finish
      if (_hasLocation == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }

      return _hasLocation!
          ? const MainScreen()
          : const LocationPermissionScreen();
    }

    // ── Not authenticated ─────────────────────────────────────────────────
    // Check saved userSpace to decide what to show
    final space = state.userSpace;

    if (space == 'store') {
      // Vendor chose store space but has no active session → sign in as store
      logger.d('🔓 No session, space=store → SignInScreen(store)');
      return const SignInScreen(space: 'store');
    }

    // Default: show welcome so user can pick their space
    logger.d('🔓 No session → WelcomeScreen');
    return const WelcomeScreen();
  }
}
