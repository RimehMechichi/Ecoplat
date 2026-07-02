import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import 'account_screen.dart';
import '../../views/privacy_policy_screen.dart';
import '../../../paiement/views/payment_methods_screen.dart';
import '../../../auth/controller/sign_in_controller.dart';
import '../../../Welcome_main/main_screen_user.dart';
import '../../../customer_features/orders/state/order_state.dart';
import '../../../../l10n/app_localizations.dart';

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
    final userState = ref.watch(userProfileControllerProvider);
    final user = userState.user;
    final l10n = AppLocalizations.of(context);

    final hasStore = authState.authResponse?.hasStore ?? false;
    final shouldShowCustomerOrderStats =
        widget.showCustomerOrderStats && !hasStore;
    final ordersState = shouldShowCustomerOrderStats
        ? ref.watch(ordersControllerProvider)
        : null;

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
            Row(
              children: [
                // Language selector button
                IconButton(
                  icon: const Icon(Icons.language_outlined),
                  onPressed: () => _showLanguageSelector(context),
                  tooltip: l10n?.language ?? AppStrings.language,
                ),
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
      body: userState.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            )
          : userState.error != null && user == null
          ? _buildErrorState(userState.error!)
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Profile Header Card
                  Container(
                    margin: const EdgeInsets.all(AppDimensions.paddingL),
                    padding: const EdgeInsets.all(AppDimensions.paddingL),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusL,
                      ),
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
                        const SizedBox(width: AppDimensions.paddingL),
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
                                  const SizedBox(width: AppDimensions.paddingS),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDimensions.paddingS,
                                      vertical: AppDimensions.paddingXS,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppDimensions.radiusM,
                                      ),
                                    ),
                                    child: Text(
                                      AppStrings.ecoMember,
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.success,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppDimensions.paddingXS),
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
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingL,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.paddingL,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusL,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            _ordersCountText(ordersState),
                            AppStrings.orders,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: AppDimensions.paddingXL),

                  // MY ACTIVITY Section
                  _buildSectionHeader(AppStrings.myActivity),
                  _buildMenuItem(
                    icon: Icons.list_alt_outlined,
                    title: AppStrings.myOrders,
                    onTap: () => ref.read(navIndexProvider.notifier).state = 3,
                  ),
                  _buildMenuItem(
                    icon: Icons.shopping_cart_outlined,
                    title: AppStrings.myCart,
                    onTap: () => ref.read(navIndexProvider.notifier).state = 2,
                  ),
                  _buildMenuItem(
                    icon: Icons.payment_outlined,
                    title: AppStrings.paymentMethods,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PaymentMethodsScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: AppDimensions.paddingL),

                  // ACCOUNT Section
                  _buildSectionHeader(AppStrings.account),
                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    title: AppStrings.accountSettings,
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
                    title: AppStrings.contactUs,
                    onTap: () {
                      showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusL,
                            ),
                          ),
                          title: Text(
                            AppStrings.contactUs,
                            style: AppTextStyles.headline6,
                          ),
                          content: Text(
                            AppStrings.contactUsMessage,
                            style: AppTextStyles.bodyMedium,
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
                    title: AppStrings.privacyPolicy,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacyPolicyScreen(),
                        ),
                      );
                    },
                  ),
                  // Language selector as a menu item
                  _buildMenuItem(
                    icon: Icons.language_outlined,
                    title: l10n?.language ?? AppStrings.language,
                    onTap: () => _showLanguageSelector(context),
                  ),

                  const SizedBox(height: AppDimensions.paddingL),

                  // Logout
                  _buildMenuItem(
                    icon: Icons.logout_outlined,
                    title: AppStrings.logout,
                    iconColor: AppColors.error,
                    textColor: AppColors.error,
                    onTap: () => _handleLogout(signInController, hasStore),
                  ),

                  const SizedBox(height: AppDimensions.paddingXXL),
                ],
              ),
            ),
    );
  }

  // ── Language Selector ─────────────────────────────────────────────────────

  void _showLanguageSelector(BuildContext context) {
    final selectedLocale = ref.read(localeControllerProvider);
    final l10n = AppLocalizations.of(context);

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusL),
        ),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppDimensions.paddingL),
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingL,
                ),
                child: Text(
                  l10n?.language ?? AppStrings.language,
                  style: AppTextStyles.headline6.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.paddingM),
              // Language options
              _buildLanguageOption(
                context,
                locale: const Locale('fr'),
                flag: 'FR',
                name: LocalizationService.languageName(const Locale('fr')),
                subtitle: 'French',
                isSelected: selectedLocale.languageCode == 'fr',
              ),
              _buildLanguageOption(
                context,
                locale: const Locale('en'),
                flag: 'EN',
                name: 'English',
                subtitle: 'Anglais',
                isSelected: selectedLocale.languageCode == 'en',
              ),
              _buildLanguageOption(
                context,
                locale: const Locale('ar'),
                flag: 'AR',
                name: LocalizationService.languageName(const Locale('ar')),
                subtitle: 'Arabic',
                isSelected: selectedLocale.languageCode == 'ar',
              ),
              const SizedBox(height: AppDimensions.paddingM),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(
    BuildContext context, {
    required Locale locale,
    required String flag,
    required String name,
    required String subtitle,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () async {
        Navigator.pop(context);
        await _changeLanguage(locale);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingL,
          vertical: AppDimensions.paddingM,
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingL,
          vertical: AppDimensions.paddingXS,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: AppDimensions.paddingL),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.primary,
                size: AppDimensions.iconL,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeLanguage(Locale locale) async {
    await ref.read(localeControllerProvider.notifier).setLocale(locale);

    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${l10n?.language ?? AppStrings.language}: ${LocalizationService.languageName(locale)}',
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: AppDimensions.iconXL,
            color: AppColors.error,
          ),
          const SizedBox(height: AppDimensions.paddingL),
          Text(
            error,
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.paddingL),
          ElevatedButton(
            onPressed: _loadUserData,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusL),
              ),
            ),
            child: Text(
              AppStrings.retry,
              style: AppTextStyles.buttonMedium.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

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

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.headline5.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingXS),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingL,
        vertical: AppDimensions.paddingS,
      ),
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
    Color iconColor = AppColors.textPrimary,
    Color textColor = AppColors.textPrimary,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor, size: AppDimensions.iconL),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppColors.textSecondary,
        size: AppDimensions.iconM,
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingL,
      ),
      visualDensity: const VisualDensity(vertical: -2),
    );
  }
}
