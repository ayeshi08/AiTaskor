import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Available AI Voice Styles
enum AIVoiceStyle {
  futuristic,
  calm,
  natural,
  deep,
}

/// Voice Settings State
class VoiceSettingsState {
  final bool isVoiceEnabled;
  final AIVoiceStyle voiceStyle;

  const VoiceSettingsState({
    required this.isVoiceEnabled,
    required this.voiceStyle,
  });

  VoiceSettingsState copyWith({
    bool? isVoiceEnabled,
    AIVoiceStyle? voiceStyle,
  }) {
    return VoiceSettingsState(
      isVoiceEnabled: isVoiceEnabled ?? this.isVoiceEnabled,
      voiceStyle: voiceStyle ?? this.voiceStyle,
    );
  }
}

/// Voice Settings Notifier
class VoiceSettingsNotifier extends StateNotifier<VoiceSettingsState> {
  VoiceSettingsNotifier()
      : super(const VoiceSettingsState(
    isVoiceEnabled: true,
    voiceStyle: AIVoiceStyle.futuristic,
  ));

  /// Enable or disable voice interaction
  void toggleVoice(bool value) {
    state = state.copyWith(isVoiceEnabled: value);
  }

  /// Change selected AI voice style
  void changeVoiceStyle(AIVoiceStyle style) {
    state = state.copyWith(voiceStyle: style);
  }
}

/// Provider for Voice Settings
final voiceSettingsProvider =
StateNotifierProvider<VoiceSettingsNotifier, VoiceSettingsState>(
        (ref) => VoiceSettingsNotifier());

/// Extension to get readable label for the selected voice style
extension VoiceStyleLabel on VoiceSettingsState {
  String get voiceStyleLabel {
    switch (voiceStyle) {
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
}
