import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../application/voice_setting_provider.dart';
import '../widget/setting_card.dart';
import '../widget/setting_navigation_tile.dart';
import '../widget/setting_section_tile.dart';
import '../widget/setting_switch_tile.dart';
import 'ai_voice_style_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {

  bool offlineModeEnabled = false;

  @override
  Widget build(BuildContext context) {
    final voiceSettings = ref.watch(voiceSettingsProvider);
    final voiceNotifier = ref.read(voiceSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: AppTextStyles.headline1.copyWith(
            color: AppColors.textPrimaryDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            /// ================= AI ASSISTANT =================
            const SettingsSectionTitle(title: 'AI Assistant'),
            SettingsCard(
              children: [
                SettingsSwitchTile(
                  icon: Icons.mic,
                  iconColor: AppColors.primary,
                  title: 'Voice Interaction',
                  value: voiceSettings.isVoiceEnabled,
                  onChanged: (value) {
                    voiceNotifier.toggleVoice(value);
                  },
                ),

                const Divider(height: 1),
                SettingsNavigationTile(
                  icon: Icons.graphic_eq,
                  iconColor: AppColors.primary,
                  title: 'AI Voice Style',
                  subtitle: voiceSettings.voiceStyleLabel, // optional: show current style dynamically
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AIVoiceStyleScreen(),
                      ),
                    );
                  },
                ),

              ],
            ),

            const SizedBox(height: 24),

            /// ================= SYSTEM =================
            const SettingsSectionTitle(title: 'System'),
            SettingsCard(
              children: [
                SettingsSwitchTile(
                  icon: Icons.wifi_off,
                  iconColor: Colors.orange,
                  title: 'Offline Mode',
                  value: offlineModeEnabled,
                  onChanged: (value) {
                    setState(() {
                      offlineModeEnabled = value;
                    });
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// ================= INFORMATION =================
            const SettingsSectionTitle(title: 'Information'),
            SettingsCard(
              children: [
                SettingsNavigationTile(
                  icon: Icons.privacy_tip,
                  iconColor: Colors.green,
                  title: 'Privacy Policy',
                  onTap: () {},
                ),
                const Divider(height: 1),
                SettingsNavigationTile(
                  icon: Icons.info,
                  iconColor: Colors.purple,
                  title: 'About App',
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 32),

            /// ================= VERSION =================
            Center(
              child: Text(
                'Version 1.0.2',
                style: AppTextStyles.smallInfo.copyWith(
                  color: AppColors.textSecondaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
