import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../application/voice_setting_provider.dart';


class AIVoiceStyleScreen extends ConsumerWidget {
  const AIVoiceStyleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voiceState = ref.watch(voiceSettingsProvider);
    final notifier = ref.read(voiceSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Voice Style'),
      ),
      body: ListView(
        children: AIVoiceStyle.values.map((style) {
          return RadioListTile<AIVoiceStyle>(
            value: style,
            groupValue: voiceState.voiceStyle,
            activeColor: AppColors.primary,
            title: Text(
              _label(style),
              style: AppTextStyles.featureTitle,
            ),
            subtitle: Text(
              _description(style),
              style: AppTextStyles.featureSubtitle,
            ),
            onChanged: (value) {
              if (value != null) {
                notifier.changeVoiceStyle(value);
              }
            },
          );
        }).toList(),
      ),
    );
  }

  String _label(AIVoiceStyle style) {
    switch (style) {
      case AIVoiceStyle.futuristic:
        return 'Futuristic';
      case AIVoiceStyle.calm:
        return 'Calm';
      case AIVoiceStyle.natural:
        return 'Natural';
      case AIVoiceStyle.deep:
        return 'Deep';
    }
  }

  String _description(AIVoiceStyle style) {
    switch (style) {
      case AIVoiceStyle.futuristic:
        return 'AI robotic & modern tone';
      case AIVoiceStyle.calm:
        return 'Soft and relaxing voice';
      case AIVoiceStyle.natural:
        return 'Human-like conversational voice';
      case AIVoiceStyle.deep:
        return 'Strong and authoritative tone';
    }
  }
}
