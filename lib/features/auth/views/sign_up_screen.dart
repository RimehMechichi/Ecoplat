import 'dart:io';

import '../../Welcome_main/client_nav_bar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../components/buttons/socal_button.dart';
import '../../../../components/welcome_text.dart';

import '../../../core/core.dart';
import '../components/sign_up_form.dart';

class SignUpScreen extends ConsumerWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(signInControllerProvider);

    if (controller.authResponse != null) {
      ref.invalidate(signInControllerProvider);

      Future.microtask(() {
        ref.read(navIndexProvider.notifier).state = 0;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.signUp,
          style: AppTextStyles.headline6,
        ),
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

                const SignUpForm(),
                const SizedBox(height: AppDimensions.paddingM),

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

                const SizedBox(height: AppDimensions.paddingM),
                if (Platform.isIOS)
                  SocalButton(
                    press: () async {
                      await ref
                          .read(signInControllerProvider.notifier)
                          .signInWithApple();
                      if (controller.errorMessage != null) {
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
                    text: AppStrings.signUpWithApple,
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
                    if (controller.errorMessage != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(controller.errorMessage!),
                          backgroundColor: AppColors.error,
                        ),
                      );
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