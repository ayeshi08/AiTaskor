import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

final voiceViewModelProvider =
StateNotifierProvider<VoiceViewModel, bool>((ref) => VoiceViewModel());

class VoiceViewModel extends StateNotifier<bool> {
  VoiceViewModel() : super(false);

  late stt.SpeechToText _speech;
  String lastWords = "";

  Future<void> init() async {
    _speech = stt.SpeechToText();
    await _speech.initialize();
  }

  Future<void> startListening() async {
    state = true;
    await _speech.listen(
      onResult: (val) {
        lastWords = val.recognizedWords;
      },
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
    state = false;
  }
}
