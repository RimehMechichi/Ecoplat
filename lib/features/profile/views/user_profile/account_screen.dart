import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/profile/views/user_profile/change_password_screen.dart';
import 'package:ecoplat/features/profile/views/user_profile/edit_profile_screen.dart';
import 'package:ecoplat/features/paiement/views/payment_methods_screen.dart';
import 'package:ecoplat/features/profile/views/user_profile/change_phone_screen.dart';
import 'package:ecoplat/features/auth/models/auth_response.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(signInControllerProvider);
    final user = authState.authResponse;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.account,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(context, user),
            const SizedBox(height: AppDimensions.paddingXL),

            // Account Options
            _buildAccountOptions(context, ref),
            const SizedBox(height: AppDimensions.paddingXL),

            // Payment Methods
            _buildPaymentSection(context),
            const SizedBox(height: AppDimensions.paddingXL),

            // Danger Zone
            _buildDangerZone(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, AuthResponse? user) {
    final displayName = user?.userDisplayName ?? AppStrings.guest;
    final email = user?.userEmail ?? AppStrings.noEmail;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primary,
            child: Text(
              displayName.isNotEmpty ? displayName.substring(0, 1).toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 28,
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
                  email,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
            },
            icon: Icon(
              Icons.edit,
              color: AppColors.primary,
              size: AppDimensions.iconL,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountOptions(BuildContext context, WidgetRef ref) {
    final items = [
      {
        'icon': Icons.person_outline,
        'title': AppStrings.editProfile,
        'subtitle': AppStrings.editProfileSubtitle,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EditProfileScreen(),
            ),
          );
        },
      },
      {
        'icon': Icons.lock_outline,
        'title': AppStrings.changePassword,
        'subtitle': AppStrings.changePasswordSubtitle,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ChangePasswordScreen(),
            ),
          );
        },
      },
      {
        'icon': Icons.phone_outlined,
        'title': AppStrings.changePhoneNumber,
        'subtitle': AppStrings.changePhoneNumberSubtitle,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ChangePhoneScreen(),
            ),
          );
        },
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.accountSettings,
          style: AppTextStyles.headline6,
        ),
        const SizedBox(height: AppDimensions.paddingM),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            side: BorderSide(color: AppColors.border),
          ),
          child: Column(
            children: items.map((item) {
              return _buildMenuItem(
                context: context,
                icon: item['icon'] as IconData,
                title: item['title'] as String,
                subtitle: item['subtitle'] as String,
                onTap: item['onTap'] as VoidCallback,
                isLast: items.indexOf(item) == items.length - 1,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(
            icon,
            color: AppColors.primary,
            size: AppDimensions.iconL,
          ),
          title: Text(
            title,
            style: AppTextStyles.bodyMedium,
          ),
          subtitle: Text(
            subtitle,
            style: AppTextStyles.bodySmall,
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: AppDimensions.iconS,
            color: AppColors.textSecondary,
          ),
          onTap: onTap,
        ),
        if (!isLast) Divider(color: AppColors.divider),
      ],
    );
  }

  Widget _buildPaymentSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.paymentMethods,
              style: AppTextStyles.headline6,
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PaymentMethodsScreen(),
                  ),
                );
              },
              child: Text(
                AppStrings.viewAll,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingM),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            side: BorderSide(color: AppColors.border),
          ),
          child: ListTile(
            leading: Icon(
              Icons.credit_card,
              color: AppColors.primary,
              size: AppDimensions.iconL,
            ),
            title: Text(
              AppStrings.noPaymentMethods,
              style: AppTextStyles.bodyMedium,
            ),
            subtitle: Text(
              AppStrings.addPaymentMethod,
              style: AppTextStyles.bodySmall,
            ),
            trailing: Icon(
              Icons.add_circle_outline,
              color: AppColors.primary,
              size: AppDimensions.iconL,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PaymentMethodsScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDangerZone(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.dangerZone,
          style: AppTextStyles.headline6.copyWith(
            color: AppColors.error,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingM),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
          ),
          child: ListTile(
            leading: Icon(
              Icons.delete_outline,
              color: AppColors.error,
              size: AppDimensions.iconL,
            ),
            title: Text(
              AppStrings.deleteAccount,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.error,
              ),
            ),
            subtitle: Text(
              AppStrings.deleteAccountSubtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.error,
              ),
            ),
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: AppDimensions.iconS,
              color: AppColors.error,
            ),
            onTap: () => _showDeleteAccountDialog(context, ref),
          ),
        ),
      ],
    );
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppStrings.confirmDeleteAccount,
          style: AppTextStyles.headline6.copyWith(
            color: AppColors.error,
          ),
        ),
        content: Text(
          AppStrings.confirmDeleteAccountMessage,
          style: AppTextStyles.bodyMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppStrings.cancel,
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Call delete account logic here
              final controller = ref.read(manageProfileControllerProvider.notifier);
              final authState = ref.read(signInControllerProvider);
              
              if (authState.authResponse != null) {
                try {
                  await controller.deleteAccount(
                    userId: authState.authResponse!.userId,
                    token: authState.authResponse!.token,
                  );
                  
                  if (context.mounted) {
                    SnackbarService.showSuccess(
                      context,
                      AppStrings.accountDeleted,
                    );
                    Navigator.pushReplacementNamed(context, '/');
                  }
                } catch (e) {
                  if (context.mounted) {
                    SnackbarService.showError(
                      context,
                      AppStrings.errorDeletingAccount,
                    );
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}