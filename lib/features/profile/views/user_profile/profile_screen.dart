import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import 'account_screen.dart';
import '../../../auth/views/sign_in_screen.dart';
import '../../../Welcome_main/main_screen.dart';
import '../../views/privacy_policy_screen.dart';
//import 'package:ecoplat/features/store_features/profile/views/store_profile_edit_screen.dart';
//import 'package:ecoplat/features/auth/controller/sign_in_controller.dart';
import '../../controller/manage_profile.dart';
import '../../../paiement/views/payment_methods_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isDataLoaded = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isDataLoaded || _isLoading) return;

      final existingUser = ref.read(userProfileControllerProvider).user;
      if (existingUser != null) {
        _isDataLoaded = true;
        return;
      }

      final authState = ref.read(signInControllerProvider);
      final authResponse = authState.authResponse;

      if (authResponse != null && authResponse.token.isNotEmpty) {
        _isLoading = true;
        _loadUserByToken(authResponse.token);
      }
    });
  }

  void _loadUserByToken(String token) {
    logger.d("Loading user by token using /wp/v2/users/me");
    
    ref.read(userProfileControllerProvider.notifier)
        .loadUser(0, token)
        .then((_) {
          _isDataLoaded = true;
          _isLoading = false;
          logger.d("✅ User loaded successfully");
        })
        .catchError((e) {
          logger.e("❌ Error loading user by token: $e");
          _isLoading = false;
          _isDataLoaded = true;
        });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      signInControllerProvider,
      (previous, next) {
        if (!_isDataLoaded && !_isLoading && next.authResponse?.token.isNotEmpty == true) {
          logger.d("ProfileScreen detected authResponse from provider. Loading user by token.");
          _loadUserByToken(next.authResponse!.token);
        }
      },
    );

    final state = ref.watch(signInControllerProvider);
    final controller = ref.read(signInControllerProvider.notifier);
    final profileState = ref.watch(manageProfileControllerProvider);
    final profileController = ref.read(manageProfileControllerProvider.notifier);

    final userState = ref.watch(userProfileControllerProvider);
    final user = userState.user;

    logger.d(
      "🔍 ProfileScreen build: userId=${state.authResponse?.userId}, hasStore=${state.authResponse?.hasStore}",
    );

    final displayName = user?.fullName ?? state.authResponse?.userDisplayName ?? AppStrings.guest;
    final userEmail = state.authResponse?.userEmail ?? AppStrings.noEmail;
    final hasStore = state.authResponse?.hasStore ?? false;

    // Stats - using hardcoded values since they're not in the User model
    const ordersCount = 12;
    const favouritesCount = 4;
    const ecoPoints = 238;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              displayName,
              style: AppTextStyles.headline5.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {
                    AppRoutes.navigateTo(context, AppRoutes.notifications);
                  },
                ),
              ],
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: (userState.isLoading && user == null) || _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Profile Header Card
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            displayName.isNotEmpty
                                ? displayName.substring(0, 1).toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    displayName,
                                    style: AppTextStyles.headline6.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F5E9),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Eco member',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.success,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userEmail,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Stats Row
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem('$ordersCount', 'Orders'),
                        _buildStatItem('$favouritesCount', 'Favourites'),
                        _buildStatItem('$ecoPoints pts', 'Eco points'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // MY ACTIVITY Section
                  _buildSectionHeader('MY ACTIVITY'),
                  _buildMenuItem(
                    icon: Icons.list_alt_outlined,
                    title: 'My orders',
                    onTap: () => ref.read(navIndexProvider.notifier).state = 3,
                  ),
                  _buildMenuItem(
                    icon: Icons.shopping_cart_outlined,
                    title: 'My cart',
                    onTap: () => ref.read(navIndexProvider.notifier).state = 2,
                  ),
                  _buildMenuItem(
                    icon: Icons.payment_outlined,
                    title: 'Payment methods',
                    onTap: () {
                      Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PaymentMethodsScreen(),
                            ),
                      );                    
                    },
                  ),

                  const SizedBox(height: 16),

                  // ACCOUNT Section
                  _buildSectionHeader('ACCOUNT'),
                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    title: 'Account settings',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AccountScreen(),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.phone_outlined,
                    title: 'Contact us',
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
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusL,
                            ),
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
                  _buildMenuItem(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy policy',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacyPolicyScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Logout and Delete Account
                  _buildMenuItem(
                    icon: Icons.logout_outlined,
                    title: 'Log out',
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: () {
                      controller.logout();
                      if (!context.mounted) return;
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
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.delete_outline,
                    title: 'Delete account',
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: profileState.isLoading ? null : () {
                      // Use a separate method to handle the async operation
                      _handleDeleteAccount(context, profileController, state, hasStore);
                    },
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  // Helper method to handle delete account - using dynamic for state type
  void _handleDeleteAccount(
    BuildContext context,
    ManageProfileController profileController,
    dynamic state,
    bool hasStore,
  ) {
    // Call the async method without awaiting it here
    _deleteAccountAsync(context, profileController, state, hasStore);
  }

  // Async delete account logic
  Future<void> _deleteAccountAsync(
    BuildContext context,
    ManageProfileController profileController,
    dynamic state,
    bool hasStore,
  ) async {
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

    final error = ref.read(manageProfileControllerProvider).error;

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
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.headline5.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback? onTap,
    Color iconColor = Colors.black87,
    Color textColor = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor, size: 24),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.grey,
        size: 20,
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      visualDensity: const VisualDensity(vertical: -2),
    );
  }
}