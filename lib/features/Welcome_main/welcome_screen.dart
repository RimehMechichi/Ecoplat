import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';

import 'package:ecoplat/features/auth/views/sign_in_screen.dart';
import 'package:ecoplat/features/localisation/views/location_permession_screen.dart';
import 'package:ecoplat/features/Welcome_main/client_nav_bar.dart';
import 'package:ecoplat/core/constants/auth_local_storage.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.portrait) {
            return _buildPortraitLayout(context);
          } else {
            return _buildLandscapeLayout(context);
          }
        },
      ),
    );
  }

  Widget _buildPortraitLayout(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Image.asset('assets/images/back.png', fit: BoxFit.cover),
        ),
        const SizedBox(height: AppDimensions.paddingXL),
        Expanded(child: _buildBottomContent(context)),
      ],
    );
  }

  Widget _buildLandscapeLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Image.asset('assets/images/back.png', fit: BoxFit.cover),
        ),
        Expanded(child: _buildBottomContent(context)),
      ],
    );
  }

  Widget _buildBottomContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingXL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            AppStrings.welcomeMessage,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingXL),

          // Client Button
          CustomButton(
            text: AppStrings.clientSpace,
            onPressed: () async {
              try {
                await AuthLocalStorage.saveUserSpace("client");
                if (!context.mounted) return;

                final location = await AuthLocalStorage.getLocationUser();
                if (!context.mounted) return;

                if (location == null) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LocationPermissionScreen(),
                    ),
                  );
                } else {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainScreen(),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  SnackbarService.showError(
                    context,
                    AppStrings.errorLoadingSpace,
                  );
                }
              }
            },
            icon: Icons.person,
          ),
          const SizedBox(height: AppDimensions.paddingM),

          // Store Button
          CustomButton(
            text: AppStrings.storeSpace,
            onPressed: () async {
              try {
                await AuthLocalStorage.saveUserSpace("store");
                if (!context.mounted) return;

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SignInScreen(space: "store"),
                  ),
                );
              } catch (e) {
                if (context.mounted) {
                  SnackbarService.showError(
                    context,
                    AppStrings.errorLoadingSpace,
                  );
                }
              }
            },
            icon: Icons.store,
          ),
          const SizedBox(height: AppDimensions.paddingM),

          // Contact Button
          TextButton(
            onPressed: () {
              // Show contact dialog or navigate to contact page
              DialogService.showInfoDialog(
                context,
                title: AppStrings.contactUs,
                message: AppStrings.contactUsMessage,
                buttonText: AppStrings.close,
              );
            },
            child: Text(
              AppStrings.contactUsQuestion,
              style: AppTextStyles.link,
            ),
          ),
        ],
      ),
    );
  }
}