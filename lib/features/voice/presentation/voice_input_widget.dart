import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'voice_viewmodel.dart';

class VoiceInputWidget extends ConsumerWidget {
  final Function(String) onResult;

  VoiceInputWidget({required this.onResult});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isListening = ref.watch(voiceViewModelProvider);

    return GestureDetector(
      onTapDown: (_) => ref.read(voiceViewModelProvider.notifier).startListening(),
      onTapUp: (_) async {
        await ref.read(voiceViewModelProvider.notifier).stopListening();
        final words = ref.read(voiceViewModelProvider.notifier).lastWords;
        if (words.isNotEmpty) onResult(words);
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        width: isListening ? 80 : 60,
        height: isListening ? 80 : 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Colors.cyanAccent, Colors.blueAccent],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.6),
              blurRadius: 12,
              spreadRadius: 2,
            )
          ],
        ),
        child: Icon(
          isListening ? Icons.mic : Icons.mic_none,
          color: Colors.white,
          size: 36,
        ),
      ),
    );
  }
}
