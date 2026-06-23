import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecoplat/core/core.dart';
import '../controller/dashboard_controller.dart';
import '../model/store_stats.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/summary_card.dart';

class DashboardScreenStore extends ConsumerWidget {
  const DashboardScreenStore({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          AppStrings.dashboard,
          style: AppTextStyles.headline4,
        ),
      ),
      body: dashboardState.when(
        data: (stats) {
          return RefreshIndicator(
            onRefresh: () async {
              await ref.read(dashboardControllerProvider.notifier).loadStats();
            },
            color: AppColors.primary,
            backgroundColor: AppColors.background,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryGrid(stats),
                  const SizedBox(height: AppDimensions.paddingXL),
                  WeeklySalesChart(salesData: stats.weeklySales),
                  const SizedBox(height: AppDimensions.paddingXL),
                  OrdersStatusChart(
                    pending: stats.pendingOrders,
                    completed: stats.completedOrders,
                    processing: stats.processingOrders,
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          );
        },
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: AppDimensions.iconXL,
              ),
              const SizedBox(height: AppDimensions.paddingL),
              Text(
                '${AppStrings.error}: ${error.toString()}',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.paddingL),
              CustomButton(
                text: AppStrings.retry,
                onPressed: () =>
                    ref.read(dashboardControllerProvider.notifier).loadStats(),
                icon: Icons.refresh,
              ),
            ],
          ),
        ),
        loading: () => const LoadingWidget(message: AppStrings.loadingDashboard),
      ),
    );
  }

  Widget _buildSummaryGrid(StoreStats stats) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: AppStrings.totalOrders,
                value: stats.totalOrders.toString(),
                icon: Icons.shopping_bag,
                color: AppColors.info,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingL),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: AppStrings.publishedProducts,
                value: stats.publishedProducts.toString(),
                icon: Icons.check_circle,
                color: AppColors.success,
              ),
            ),
            const SizedBox(width: AppDimensions.paddingL),
            Expanded(
              child: SummaryCard(
                title: AppStrings.draftProducts,
                value: stats.draftProducts.toString(),
                icon: Icons.edit_note,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
      ],
    );
  }
}