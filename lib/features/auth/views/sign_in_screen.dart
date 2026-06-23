import 'dart:io';

import '../../store_features/profile/views/complete_store_profile.dart';
import '../components/sign_in_form.dart';
import '../controller/sign_in_controller.dart';
import '../views/sign_up_screen.dart';
import '../views/sign_up_store.dart';

import '../../Welcome_main/main_screen.dart';

import '../../store_features/tab_navigator.dart';
import '../../Welcome_main/welcome_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/buttons/socal_button.dart';
import '../../../components/welcome_text.dart';
import '../../../core/core.dart';

class SignInScreen extends ConsumerStatefulWidget {
  final String? space;
  const SignInScreen({super.key, this.space = 'user'});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(signInControllerProvider);

    ref.listen<SignInState>(signInControllerProvider, (previous, next) async {
      if (next.authResponse != null) {
        logger.d("Auth response: ${next.authResponse?.userId}");
        ref.read(navIndexProvider.notifier).state = 0;

        if (next.authResponse!.hasStore) {
          logger.d("GO TO CHECK ACCOUNT STORE");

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
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainScreen()),
          );
        }
      }

      if (next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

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
}