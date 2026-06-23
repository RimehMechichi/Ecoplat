import '../components/form_info_store.dart';
import '../views/sign_in_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../models/signup_form_vendor.dart';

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
          style: AppTextStyles.headline6,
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
                  text: AppStrings.storeSignUpDescription,
                ),

                const FormInfoStore(),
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

                const SizedBox(height: AppDimensions.paddingM),
                const SizedBox(height: AppDimensions.paddingL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}