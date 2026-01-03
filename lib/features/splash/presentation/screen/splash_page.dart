import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../chat/presentation/screens/chat_page.dart';
import '../../application/splash_view_model.dart';
import '../widget/feature_card.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(splashViewModelProvider);

    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(height: height * 0.05),
              // Hero Image Section
              Expanded(
                flex: 4,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Abstract glow
                    Container(
                      width: 192, // 48 * 4 (as per Tailwind 48)
                      height: 192,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(9999),
                        // Glow effect
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 50,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    // Main image
                    Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        image: const DecorationImage(
                          image: NetworkImage(
                            "https://lh3.googleusercontent.com/aida-public/AB6AXuD02jHoIM_seoOTqAmcNxTezu8DbaHdAkQBRIcioxNM5jNT3t1TqH2FxTJdXrcqDVsY5_c2TVArLLPVPeBnGoEzvu6d5T8SqwlrM86zZ8BGXIe8oIHtj5b0Ui5gfs8bIwt2uUqgjMadpEEhIxc8anQherbDvbYsIBGXd1liwT9QnrUUIR0JM_2EtpCKo8PXS4exMN2EBbEhochJGElkPVpekwo7dBwQ3708REOZU5efINdgTDA2rR7f8XwYwIsihaIpkTY7PXy8UgOK",
                          ),
                          fit: BoxFit.contain,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Headline
              Column(
                children: [
                  Text(
                    "GenTaskor AI",
                    style: AppTextStyles.headline1.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "AI-powered Task Assistant",
                    style: AppTextStyles.headline2.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Features List
              Column(
                children: [
                  FeatureCard(
                    icon: Icons.chat_bubble_outline,
                    title: "Chat with AI",
                    subtitle: "Instant answers & ideas",
                  ),
                  const SizedBox(height: 12),
                  FeatureCard(
                    icon: Icons.task_alt,
                    title: "Turn chats into tasks",
                    subtitle: "One-click organization",
                  ),
                  const SizedBox(height: 12),
                  FeatureCard(
                    icon: Icons.mic,
                    title: "Voice & Image support",
                    subtitle: "Hands-free productivity",
                  ),
                ],
              ),

              const Spacer(),

              // Bottom Action Area
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Get Started",
                    style: AppTextStyles.buttonText,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "By continuing, you agree to our Terms & Privacy Policy.",
                style: AppTextStyles.smallInfo.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
