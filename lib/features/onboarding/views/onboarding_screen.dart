import 'package:flutter/material.dart';
import 'package:ecoplat/core/core.dart';
import 'package:ecoplat/features/auth/views/sign_in_screen.dart';
import '../components/onboard_content.dart';
import '../../../../components/dot_indicators.dart';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            Expanded(
              flex: 14,
              child: PageView.builder(
                itemCount: onboardingData.length,
                onPageChanged: (value) {
                  setState(() {
                    currentPage = value;
                  });
                },
                itemBuilder: (context, index) => OnboardContent(
                  illustration: onboardingData[index]["illustration"],
                  title: onboardingData[index]["title"],
                  text: onboardingData[index]["text"],
                ),
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                onboardingData.length,
                (index) => DotIndicator(
                  isActive: index == currentPage,
                  activeColor: AppColors.primary,
                  inActiveColor: AppColors.textHint,
                ),
              ),
            ),
            const Spacer(flex: 2),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingL,
              ),
              child: CustomButton(
                text: AppStrings.getStarted,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignInScreen(),
                    ),
                  );
                },
                icon: Icons.arrow_forward,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// Demo data for our Onboarding screen
List<Map<String, dynamic>> onboardingData = [
  {
    "illustration": "assets/Illustrations/Illustrations_1.svg",
    "title": AppStrings.onboardingTitle1,
    "text": AppStrings.onboardingText1,
  },
  {
    "illustration": "assets/Illustrations/Illustrations_2.svg",
    "title": AppStrings.onboardingTitle2,
    "text": AppStrings.onboardingText2,
  },
  {
    "illustration": "assets/Illustrations/Illustrations_3.svg",
    "title": AppStrings.onboardingTitle3,
    "text": AppStrings.onboardingText3,
  },
];