import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ecoplat/core/core.dart';

import 'package:ecoplat/features/Welcome_main/main_screen.dart';
import 'package:ecoplat/features/Welcome_main/welcome_screen.dart';
import 'package:ecoplat/features/store_features/tab_navigator.dart';
import 'package:ecoplat/features/auth/components/sign_in_form.dart';
import 'package:ecoplat/features/auth/views/sign_up_screen.dart';
import 'package:ecoplat/features/auth/views/sign_up_store.dart';
import 'package:ecoplat/features/auth/views/complete_store_profile.dart';

class SignInScreen extends ConsumerStatefulWidget {
  final String? space;

  const SignInScreen({
    super.key,
    this.space = 'user',
  });

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  ProviderSubscription? _listener;

  @override
  void initState() {
    super.initState();

    _listener = ref.listenManual(
      signInControllerProvider,
      (previous, next) async {
        if (next.authResponse != null) {
          logger.d("Auth response: ${next.authResponse?.userId}");

          ref.read(navIndexProvider.notifier).state = 0;

          if (next.authResponse?.hasStore ?? false) {
            try {
              final profileCompleted =
                  ref.read(profileCompletedProvider);

              if (!profileCompleted) {
                if (!mounted) return;

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CompleteStoreProfile(),
                  ),
                );
              } else {
                if (!mounted) return;

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TabNavigatorStore(),
                  ),
                );
              }
            } catch (e) {
              logger.e("Failed to load store: $e");

              if (!mounted) return;

              SnackbarService.showError(
                context,
                AppStrings.errorStoreProfileLoad,
              );
            }
          } else {
            if (!mounted) return;

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const MainScreen(),
              ),
            );
          }
        }

        if (next.errorMessage != null && mounted) {
          SnackbarService.showError(
            context,
            next.errorMessage!,
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _listener?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(signInControllerProvider);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingL,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppDimensions.paddingL),

                Center(
                  child: Image.asset(
                    'assets/images/logo.png',
                    height: 35,
                  ),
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
                      SignInForm(),

                      const SizedBox(height: AppDimensions.paddingL),

                      GestureDetector(
                        onTap: () {
                          if (widget.space == "store") {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SignUpStore(),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SignUpScreen(),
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
                                style: TextStyle(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: AppDimensions.paddingL),

                      if (Platform.isIOS)
                        SocalButton(
                          press: () async {
                            await ref
                                .read(
                                  signInControllerProvider.notifier,
                                )
                                .signInWithApple();

                            if (!mounted) return;

                            final state =
                                ref.read(signInControllerProvider);

                            if (state.errorMessage != null) {
                              SnackbarService.showError(
                                context,
                                state.errorMessage!,
                              );
                            }
                          },
                          text: AppStrings.signInWithApple,
                          borderColor: AppColors.primary,
                          icon: SvgPicture.asset(
                            'assets/icons/apple.svg',
                          ),
                        ),

                      const SizedBox(height: AppDimensions.paddingL),

                      SocalButton(
                        press: () async {
                          await ref
                              .read(
                                signInControllerProvider.notifier,
                              )
                              .signInWithGoogle();

                          if (!mounted) return;

                          final state =
                              ref.read(signInControllerProvider);

                          if (state.errorMessage != null) {
                            SnackbarService.showError(
                              context,
                              state.errorMessage!,
                            );
                          }
                        },
                        text: AppStrings.signInWithGoogle,
                        borderColor: AppColors.primary,
                        icon: SvgPicture.asset(
                          'assets/icons/google.svg',
                        ),
                      ),

                      const SizedBox(height: AppDimensions.paddingL),

                      Align(
                        alignment: Alignment.center,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const WelcomeScreen(),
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
}