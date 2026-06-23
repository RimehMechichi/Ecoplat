import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';

import 'package:ecoplat/features/Welcome_main/main_screen.dart';
import 'package:ecoplat/features/store_features/tab_navigator.dart';
import 'package:ecoplat/features/Welcome_main/welcome_screen.dart';
import 'package:ecoplat/features/localisation/views/location_permession_screen.dart';
import 'package:ecoplat/services/auth_local_storage.dart';

class MainScreenUser extends ConsumerWidget {
  const MainScreenUser({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(signInControllerProvider);

    logger.d(
      "IN MAIN SCREEN USER Auth response id has store ${state.authResponse?.userId} ${state.authResponse?.hasStore}",
    );

    // Show loading state
    if (state.isLoading) {
      return const LoadingWidget(message: AppStrings.loading);
    }

    // Handle error state
    if (state.errorMessage != null) {
      return ErrorStateWidget(
        message: state.errorMessage!,
        onRetry: () {
          // Refresh logic - could retry loading
          ref.refresh(signInControllerProvider);
        },
        buttonText: AppStrings.retry,
      );
    }

    // User is authenticated
    if (state.authResponse != null) {
      // Store user - redirect to store dashboard
      if (state.authResponse!.hasStore) {
        return const TabNavigatorStore();
      } else {
        // Regular user - check location
        return FutureBuilder<Map<String, double>?>(
          future: AuthLocalStorage.getLocationUser(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingWidget(message: AppStrings.loadingLocation);
            }

            if (snapshot.hasError) {
              logger.e("Error loading location: ${snapshot.error}");
              return ErrorStateWidget(
                message: AppStrings.errorLoadingLocation,
                onRetry: () {
                  // Refresh the future
                },
                buttonText: AppStrings.retry,
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              return const MainScreen();
            } else {
              return const LocationPermissionScreen();
            }
          },
        );
      }
    }

    // User is not authenticated
    return const WelcomeScreen();
  }
}