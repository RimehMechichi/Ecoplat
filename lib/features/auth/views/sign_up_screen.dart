// lib/features/auth/views/sign_up_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ecoplat/core/core.dart';

import 'package:ecoplat/features/Welcome_main/main_screen.dart';
import 'package:ecoplat/features/auth/components/sign_up_form.dart';

class SignUpScreen extends ConsumerWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(signInControllerProvider);

    // Auto-navigate to main if already authenticated
    if (controller.authResponse != null) {
      ref.invalidate(signInControllerProvider);

      Future.microtask(() {
        if (context.mounted) {
          ref.read(navIndexProvider.notifier).state = 0;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainScreen()),
          );
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.signUp),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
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
                  title: AppStrings.createAccountTitle,
                  text: AppStrings.signUpDescription,
                ),

                // Sign Up Form
                const SignUpForm(),
                const SizedBox(height: AppDimensions.paddingL),

                Center(
                  child: Text.rich(
                    TextSpan(
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      text: AppStrings.alreadyHaveAccount,
                      children: <TextSpan>[
                        TextSpan(
                          text: AppStrings.signIn,
                          style: TextStyle(color: AppColors.primary),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              ref.read(navIndexProvider.notifier).state = 4;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MainScreen(),
                                ),
                              );
                            },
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
                          .read(signInControllerProvider.notifier)
                          .signInWithApple();
                      if (controller.errorMessage != null && context.mounted) {
                        SnackbarService.showError(context, controller.errorMessage!);
                      }
                    },
                    text: AppStrings.signUpWithApple,
                    borderColor: AppColors.primary,
                    icon: SvgPicture.asset('assets/icons/apple.svg'),
                  ),

                if (Platform.isIOS) const SizedBox(height: AppDimensions.paddingM),

                SocalButton(
                  press: () async {
                    await ref
                        .read(signInControllerProvider.notifier)
                        .signInWithGoogle();
                    if (controller.errorMessage != null && context.mounted) {
                      SnackbarService.showError(context, controller.errorMessage!);
                    }
                  },
                  text: AppStrings.signUpWithGoogle,
                  borderColor: AppColors.primary,
                  icon: SvgPicture.asset('assets/icons/google.svg'),
                ),
                const SizedBox(height: AppDimensions.paddingL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}