import 'dart:io';

import '../../store_features/profile/views/complete_store_profile.dart';
import '../components/sign_in_form.dart';
import '../views/sign_up_screen.dart';
import '../views/sign_up_store.dart';

import '../../Welcome_main/client_nav_bar.dart';
import '../state/sign_in_state.dart';
import '../../store_features/tab_navigator.dart';
import '../../Welcome_main/welcome_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/core.dart';

class SignInScreen extends ConsumerStatefulWidget {
  final String? space;
  const SignInScreen({super.key, this.space = 'user'});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  bool _initialLoadDone = false;

  @override
  void initState() {
    super.initState();
    // ✅ Try to restore session when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoreSession();
    });
  }

  Future<void> _restoreSession() async {
    if (_initialLoadDone) return;
    _initialLoadDone = true;

    final token = await AuthLocalStorage.getToken();
    if (token != null && token.isNotEmpty) {
      logger.d('🔄 Restoring session on app start...');
      await ref.read(signInControllerProvider.notifier).loadUser();
    } else {
      logger.d('ℹ️ No token found, user needs to login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(signInControllerProvider);

    ref.listen<SignInState>(signInControllerProvider, (previous, next) async {
      // ✅ Handle successful authentication
      if (next.authResponse != null && next.authResponse != previous?.authResponse) {
        logger.d("✅ Auth successful: userId=${next.authResponse?.userId}");
        ref.read(navIndexProvider.notifier).state = 0;

        // Handle navigation after login
        _handleSuccessfulLogin(next);
      }

      // Handle errors
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    // ✅ Show loading while restoring session
    if (controller.isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Restoring session...'),
            ],
          ),
        ),
      );
    }

    // If already logged in, navigate away (will be handled by listener)
    // This prevents showing login screen briefly

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppDimensions.paddingL),
                Center(
                  child: Image.asset('assets/images/logo.png', height: 35),
                ),
                const SizedBox(height: AppDimensions.paddingL),
                const WelcomeText(
                  title: AppStrings.welcomeToEcoplat,
                  text: AppStrings.enterEmailPassword,
                ),
                const SizedBox(height: AppDimensions.paddingL),

                Center(
                  child: Column(
                    children: [
                      const SignInForm(),
                      const SizedBox(height: AppDimensions.paddingL),

                      GestureDetector(
                        onTap: () {
                          if (widget.space == "store") {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignUpStore(),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignUpScreen(),
                              ),
                            );
                          }
                        },
                        child: Text.rich(
                          TextSpan(
                            text: AppStrings.noAccount,
                            children: [
                              TextSpan(
                                text: AppStrings.createOne,
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ],
                          ),
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingL),

                      if (Platform.isIOS)
                        SocalButton(
                          press: () async {
                            await ref
                                .read(signInControllerProvider.notifier)
                                .signInWithApple();
                            if (mounted && controller.errorMessage != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(controller.errorMessage!),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          },
                          text: AppStrings.signInWithApple,
                          borderColor: AppColors.primary,
                          icon: SvgPicture.asset('assets/icons/apple.svg'),
                        ),

                      if (Platform.isIOS)
                        const SizedBox(height: AppDimensions.paddingL),

                      SocalButton(
                        press: () async {
                          await ref
                              .read(signInControllerProvider.notifier)
                              .signInWithGoogle();

                          if (mounted && controller.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  controller.errorMessage!,
                                  style: TextStyle(color: AppColors.surface),
                                ),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        },
                        text: AppStrings.signInWithGoogle,
                        borderColor: AppColors.primary,
                        icon: SvgPicture.asset('assets/icons/google.svg'),
                      ),
                      const SizedBox(height: AppDimensions.paddingL),

                      Align(
                        alignment: Alignment.center,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const WelcomeScreen(),
                              ),
                            );
                          },
                          child: Text(
                            AppStrings.changeProfileSpace,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleSuccessfulLogin(SignInState state) {
    final response = state.authResponse!;
    
    // Clear any previous navigation to prevent duplicates
    // Use WidgetsBinding to avoid calling during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (response.hasStore) {
        logger.d("🏪 User has store, checking profile completion");

        try {
          final profileCompleted = ref.read(profileCompletedProvider);

          if (!profileCompleted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const CompleteStoreProfile()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const TabNavigatorStore()),
            );
          }
        } catch (e) {
          logger.e("Failed to load store: $e");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.errorStoreProfileLoad),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } else {
        logger.d("👤 User is customer, going to main screen");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
    });
  }
}