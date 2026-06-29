import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import 'account_screen.dart';
import '../../views/privacy_policy_screen.dart';
import '../../controller/manage_profile.dart';
import '../../../paiement/views/payment_methods_screen.dart';
import '../../../auth/controller/sign_in_controller.dart';
import '../../../Welcome_main/main_screen_user.dart';
import '../../../customer_features/orders/state/order_state.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final bool showCustomerOrderStats;

  const ProfileScreen({super.key, this.showCustomerOrderStats = true});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadUserData();
      await _loadCustomerOrdersForProfile();
    });
  }

  Future<void> _loadUserData() async {
    // Already loaded — skip
    final alreadyLoaded = ref.read(userProfileControllerProvider).user != null;
    if (alreadyLoaded) return;

    final token =
        ref.read(signInControllerProvider).authResponse?.token ??
        await AuthLocalStorage.getToken();

    if (token == null || token.isEmpty) {
      logger.w('⚠️ No token available, cannot load user');
      return;
    }

    logger.d('🔄 Loading user profile...');
    await ref.read(userProfileControllerProvider.notifier).loadUser(0, token);
  }

  Future<void> _loadCustomerOrdersForProfile() async {
    if (!widget.showCustomerOrderStats) return;

    final authResponse = ref.read(signInControllerProvider).authResponse;
    if (authResponse == null ||
        authResponse.hasStore ||
        authResponse.userId <= 0) {
      return;
    }

    await ref
        .read(ordersControllerProvider.notifier)
        .ensureLoadedForCustomer(authResponse.userId);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(signInControllerProvider);
    final signInController = ref.read(signInControllerProvider.notifier);
    final profileState = ref.watch(manageProfileControllerProvider);
    final profileController = ref.read(
      manageProfileControllerProvider.notifier,
    );
    final userState = ref.watch(userProfileControllerProvider);
    final user = userState.user;

    final hasStore = authState.authResponse?.hasStore ?? false;
    final shouldShowCustomerOrderStats =
        widget.showCustomerOrderStats && !hasStore;
    final ordersState = shouldShowCustomerOrderStats
        ? ref.watch(ordersControllerProvider)
        : null;

    const favouritesCount = 4;
    const ecoPoints = 238;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              user?.fullName ?? AppStrings.guest,
              style: AppTextStyles.headline5.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                AppRoutes.navigateTo(context, AppRoutes.notifications);
              },
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: userState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : userState.error != null && user == null
          ? _buildErrorState(userState.error!)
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
                            (user?.fullName ?? AppStrings.guest)
                                .substring(0, 1)
                                .toUpperCase(),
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
                                  Flexible(
                                    child: Text(
                                      user?.fullName ?? AppStrings.guest,
                                      style: AppTextStyles.headline6.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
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
                                user?.email ?? AppStrings.noEmail,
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

                  if (shouldShowCustomerOrderStats) ...[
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
                          _buildStatItem(
                            _ordersCountText(ordersState),
                            'Orders',
                          ),
                        ],
                      ),
                    ),
                  ],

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

                  // Logout
                  _buildMenuItem(
                    icon: Icons.logout_outlined,
                    title: 'Log out',
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: () => _handleLogout(signInController, hasStore),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(error, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadUserData,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  // ✅ ADD THIS METHOD HERE
  String _ordersCountText(OrdersState? ordersState) {
    if (ordersState == null) return '0';
    if (ordersState.loading) return '...';
    if (ordersState.error != null) return '0';
    return ordersState.orders.length.toString();
  }

  void _handleLogout(SignInController controller, bool hasStore) {
    controller.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AppRouter()),
      (route) => false,
    );
    ref.invalidate(signInControllerProvider);
  }

  Future<void> _handleDeleteAccount(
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
      if (context.mounted) DialogService.hideLoadingDialog(context);
    }

    if (!context.mounted) return;

    final error = ref.read(manageProfileControllerProvider).error;

    if (error == null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AppRouter()),
        (route) => false,
      );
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
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      visualDensity: const VisualDensity(vertical: -2),
    );
  }
}
