// lib/features/auth/views/sign_up_store.dart
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';

import 'package:ecoplat/features/auth/components/form_info_store.dart';
import 'package:ecoplat/features/auth/views/sign_in_screen.dart';
import 'package:ecoplat/features/auth/models/signup_form_vendor.dart';

class SignUpStore extends ConsumerStatefulWidget {
  const SignUpStore({super.key});

  @override
  ConsumerState<SignUpStore> createState() => _SignUpStoreState();
}

class _SignUpStoreState extends ConsumerState<SignUpStore> {
  SignupVendorForm vendorForm = SignupVendorForm.empty();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signUpControllerProvider);
    ref.read(signUpControllerProvider.notifier);

    // Auto-navigate to sign in on success
    if (state.registerResponse != null && state.registerResponse!.success) {
      Future.microtask(() {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SignInScreen()),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.signUp,
          style: AppTextStyles.headline4,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WelcomeText(
                  title: AppStrings.createStoreAccount,
                  text: AppStrings.storeSignUpDescription,
                ),

                const FormInfoStore(),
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
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignInScreen(),
                                ),
                              );
                            },
                        ),
                      ],
                    ),
                  ),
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