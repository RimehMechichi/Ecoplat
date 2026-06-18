import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';

import 'account_screen.dart';
import 'package:ecoplat/features/auth/views/sign_in_screen.dart';
import 'package:ecoplat/features/Welcome_main/main_screen.dart';
import 'package:ecoplat/features/profile/views/privacy_policy_screen.dart';
import 'package:ecoplat/features/store_features/profile/views/store_profile_edit_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(signInControllerProvider);
    final controller = ref.read(signInControllerProvider.notifier);
    final profileState = ref.watch(manageProfileControllerProvider);
    final profileController = ref.read(
      manageProfileControllerProvider.notifier,
    );

    logger.d(
      "Auth response id has store ${state.authResponse?.userId} ${state.authResponse?.hasStore}",
    );

    final userItems = [
      ListTile(
        leading: const Icon(Icons.list_alt),
        title: Text(AppStrings.myOrders),
        onTap: () => ref.read(navIndexProvider.notifier).state = 3,
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.shopping_cart),
        title: Text(AppStrings.myCart),
        onTap: () => ref.read(navIndexProvider.notifier).state = 2,
      ),
    ];

    final storeItems = [
      ListTile(
        leading: const Icon(Icons.store),
        title: Text(AppStrings.editStoreInfo),
        onTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const StoreProfileEditScreen()),
          );
        },
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.list_alt),
        title: Text(AppStrings.myProducts),
        onTap: () => ref.read(navIndexProvider.notifier).state = 2,
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.shopping_cart),
        title: Text(AppStrings.orders),
        onTap: () => ref.read(navIndexProvider.notifier).state = 3,
      ),
      const Divider(),
    ];

    final displayName = state.authResponse?.userDisplayName ?? AppStrings.guest;
    final userEmail = state.authResponse?.userEmail ?? AppStrings.noEmail;
    final hasStore = state.authResponse?.hasStore ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.myProfile,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppDimensions.paddingXL),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(AppDimensions.radiusL),
                bottomRight: Radius.circular(AppDimensions.radiusL),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        displayName.isNotEmpty ? displayName.substring(0, 1).toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.paddingL),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: AppTextStyles.headline6,
                          ),
                          const SizedBox(height: AppDimensions.paddingXS),
                          Text(
                            userEmail,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.paddingL),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
              children: [
                if (hasStore) ...[
                  ...storeItems,
                ] else ...[
                  ...userItems,
                ],

                const Divider(),
                // Add this to your userItems or storeItems list
                ListTile(
                  leading: const Icon(Icons.account_circle),
                  title: Text(AppStrings.account),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AccountScreen(),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.phone),
                  title: Text(AppStrings.contactUs),
                  onTap: () {
                    showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(
                          AppStrings.contactUs,
                          style: AppTextStyles.headline6,
                        ),
                        content: Text(
                          AppStrings.contactUsMessage,
                          style: AppTextStyles.bodyMedium,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text(
                              AppStrings.close,
                              style: AppTextStyles.buttonMedium.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const Divider(),
                ListTile(
                  leading: const Icon(Icons.policy),
                  title: Text(AppStrings.privacyPolicy),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PrivacyPolicyScreen(),
                      ),
                    );
                  },
                ),

                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete, color: AppColors.error),
                  title: Text(
                    AppStrings.deleteAccount,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  onTap: profileState.isLoading
                      ? null
                      : () async {
                          final bool? confirmed = await DialogService.showConfirmDialog(
                            context,
                            title: AppStrings.confirmDeleteAccount,
                            message: AppStrings.confirmDeleteAccountMessage,
                            confirmText: AppStrings.delete,
                            cancelText: AppStrings.cancel,
                            isDestructive: true,
                          );

                          if (confirmed != true) return;

                          if (!context.mounted) return;

                          await DialogService.showLoadingDialog(
                            context,
                            message: AppStrings.deletingAccount,
                          );

                          try {
                            await profileController.deleteAccount(
                              userId: state.authResponse!.userId,
                              token: state.authResponse!.token,
                            );
                          } finally {
                            if (context.mounted) {
                              DialogService.hideLoadingDialog(context);
                            }
                          }

                          if (!context.mounted) return;

                          final error = ref
                              .read(manageProfileControllerProvider)
                              .error;

                          if (error == null) {
                            if (hasStore) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SignInScreen(),
                                ),
                                (route) => false,
                              );
                            } else {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MainScreen(),
                                ),
                                (route) => false,
                              );
                            }
                            ref.invalidate(signInControllerProvider);
                          } else {
                            SnackbarService.showError(context, error);
                          }
                        },
                ),

                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(AppStrings.logout),
                  onTap: () async {
                    await controller.logout();
                    if (!context.mounted) return;
                    if (hasStore) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const SignInScreen()),
                        (route) => false,
                      );
                    } else {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const MainScreen()),
                        (route) => false,
                      );
                    }
                    ref.invalidate(signInControllerProvider);
                  },
                ),
                const SizedBox(height: AppDimensions.paddingL),
              ],
            ),
          ),
        ],
      ),
    );
  }
}