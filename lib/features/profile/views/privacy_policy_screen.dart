import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.privacyPolicy,
          style: AppTextStyles.headline5,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              context,
              title: AppStrings.privacyDataCollection,
              content: AppStrings.privacyDataCollectionContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyDataUsage,
              content: AppStrings.privacyDataUsageContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyDataSecurity,
              content: AppStrings.privacyDataSecurityContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyYourRights,
              content: AppStrings.privacyYourRightsContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyDataSharing,
              content: AppStrings.privacyDataSharingContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyCookies,
              content: AppStrings.privacyCookiesContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyPolicyChanges,
              content: AppStrings.privacyPolicyChangesContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyUserResponsibility,
              content: AppStrings.privacyUserResponsibilityContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyContentLicense,
              content: AppStrings.privacyContentLicenseContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyContentRemoval,
              content: AppStrings.privacyContentRemovalContent,
            ),
            _buildSection(
              context,
              title: AppStrings.privacyContact,
              content: AppStrings.privacyContactContent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, {
    required String title,
    required String content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.headline6,
        ),
        const SizedBox(height: AppDimensions.paddingS),
        Text(
          content,
          style: AppTextStyles.bodyMedium,
        ),
        const SizedBox(height: AppDimensions.paddingL),
      ],
    );
  }
}