import 'dart:io';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/utils/alarm_callback.dart';
import '../../../core/utils/dateTime_extractor.dart';
import '../../../core/utils/notification_helper.dart';
import '../../setting/application/voice_setting_provider.dart';
import '../../tasks/domain/data/task_repository.dart';
import '../../tasks/domain/data/task_repository_provider.dart';
import '../../tasks/domain/models/task.dart';
import '../../tasks/infrastructure/isar_service.dart';
import '../domain/models/chat_message.dart';
import '../infrastructure/openai_service.dart';

final chatViewModelProvider = StateNotifierProvider<ChatViewModel, ChatState>((
  ref,
) {
  final openAI = ref.read(openAIServiceProvider);
  final isar = ref.read(isarServiceProvider);
  final taskRepo = ref.read(taskRepositoryProvider);

  return ChatViewModel(ref, openAI, isar, taskRepo);
});

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final bool isListening;

  ChatState({
    required this.messages,
    this.isLoading = false,
    this.isListening = false,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    bool? isListening,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isListening: isListening ?? this.isListening,
    );
  }
}

class ChatViewModel extends StateNotifier<ChatState> {
  final Ref ref;
  final IsarService _isar;
  final OpenAIService _openAI;
  final TaskRepository taskRepo;

  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final TextEditingController textController = TextEditingController();

  ChatViewModel(this.ref, this._openAI, this._isar, this.taskRepo)
    : super(ChatState(messages: [])) {
    _initTts();
  }

  // ------------------------------
  // Initialize TTS
  // ------------------------------
  Future<void> _initTts() async {
    await _tts.setLanguage("en-US");
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.45);
  }

  // ------------------------------
  // Speech-to-Text
  // ------------------------------
  Future<void> startListening() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) return;

    final available = await _speech.initialize();
    if (!available) return;

    state = state.copyWith(isListening: true);

    _speech.listen(
      onResult: (result) {
        textController.text = result.recognizedWords;
      },
    );
  }

  void stopListening() {
    _speech.stop();
    state = state.copyWith(isListening: false);
  }

  // ------------------------------
  // Save Task from Chat Message
  // ------------------------------
  // Future<bool> saveTaskFromMessage(String message) async {
  //   final lower = message.toLowerCase();
  //
  //   // Must contain keyword
  //   if (!lower.contains("remind me")) return false;
  //
  //   // Must contain BOTH valid day/date AND time
  //   if (!hasValidDayOrDate(lower) || !hasValidTime(lower)) {
  //     return false;
  //   }
  //
  //   final task = Task()
  //     ..title = message
  //     ..description = "Created from chat"
  //     ..source = "chat";
  //
  //   await taskRepo.saveTask(task);
  //   return true;
  // }

  // ------------------------------
  // Pick and send image
  // ------------------------------
  Future<void> pickAndSendImage() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final file = File(pickedFile.path);

    final userMessage = ChatMessage(
      text: "[Image]",
      isUser: true,
      time: DateTime.now(),
      imageFile: file,
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
    );

    final aiResponse = await _openAI.askWithImage(file);

    final botMessage = ChatMessage(
      text: aiResponse,
      isUser: false,
      time: DateTime.now(),
    );

    state = state.copyWith(
      isLoading: false,
      messages: [...state.messages, botMessage],
    );

    onAIResponseReceived(aiResponse);
  }
  // ------------------------------
  // Speak text with style
  // ------------------------------
  Future<void> _speakWithStyle(String text, AIVoiceStyle style) async {
    switch (style) {
      case AIVoiceStyle.futuristic:
        await _tts.setPitch(1.2);
        await _tts.setSpeechRate(0.45);
        break;
      case AIVoiceStyle.calm:
        await _tts.setPitch(0.9);
        await _tts.setSpeechRate(0.4);
        break;
      case AIVoiceStyle.natural:
        await _tts.setPitch(1.0);
        await _tts.setSpeechRate(0.5);
        break;
      case AIVoiceStyle.deep:
        await _tts.setPitch(0.8);
        await _tts.setSpeechRate(0.35);
        break;
    }

    await _tts.speak(text);
  }

  void onAIResponseReceived(String text) {
    final voiceSettings = ref.read(voiceSettingsProvider);
    if (voiceSettings.isVoiceEnabled) {
      _speakWithStyle(text, voiceSettings.voiceStyle);
    }
  }

  Future<void> speakText(String text) async {
    await _tts.speak(text);
  }

  bool hasValidDayOrDate(String text) {
    final lower = text.toLowerCase();
    // Only match exact words
    return lower.contains(RegExp(r'\b(today|tomorrow|tonight|next week)\b')) ||
        RegExp(r'\b\d{1,2}[\/\-]\d{1,2}\b').hasMatch(lower) ||
        RegExp(
          r'\b\d{1,2}\s?(jan(uary)?|feb(ruary)?|mar(ch)?|apr(il)?|may|jun(e)?|jul(y)?|aug(ust)?|sep(tember)?|oct(ober)?|nov(ember)?|dec(ember)?)\b',
          caseSensitive: false,
        ).hasMatch(lower);
  }

  bool hasValidTime(String text) {
    final lower = text.toLowerCase();
    return RegExp(r'\b\d{1,2}\s?(am|pm)\b').hasMatch(lower) ||
        RegExp(r'\b\d{1,2}:\d{2}\b').hasMatch(lower);
  }
  Future<void> tryAutoSaveTask(String message) async {
    final lower = message.toLowerCase();

    // 🔹 Check if message is a reminder
    if (!lower.contains("remind me")) return;
    if (!hasValidDayOrDate(lower) || !hasValidTime(lower)) return;

    // 🔹 Extract reminder time
    final remindAt = DateTimeExtractor.extract(message);
    if (remindAt == null) return;

    // ⛔ Prevent past reminders
    if (remindAt.isBefore(DateTime.now())) return;

    // 🔹 Create Task object
    final task = Task()
      ..title = message
      ..description = "Created automatically"
      ..source = "auto"
      ..remindAt = remindAt;

    // 🔹 Save task in local DB
    await taskRepo.saveTask(task);

    // 🔹 Save task in Firestore (Step 2)
    final token = await FirebaseMessaging.instance.getToken();

    await NotificationHelper.saveTaskToFirestore(
      title: task.title,
      description: task.description ?? "",
      remindAt: task.remindAt!, // ✅ DateTime
      fcmToken: token ?? "",
    );




    print('Task remindAt: ${task.remindAt}');

    // 🔹 Schedule local notification
    await NotificationHelper.scheduleNotification(
      id: task.id ?? DateTime.now().millisecondsSinceEpoch,
      title: "Reminder: ${task.title}",
      body: task.description ?? "",
      scheduledDate: task.remindAt!,
    );

    // 🔹 Schedule background alarm (will work even if app is killed)
    await AndroidAlarmManager.oneShotAt(
      task.remindAt!,
      task.id ?? DateTime.now().millisecondsSinceEpoch,
      alarmCallback,
      exact: true,
      wakeup: true,
    );

    print('✅ Scheduled notification & saved to Firestore: ${task.title} at ${task.remindAt}');
  }

  Future<void> tryManualSaveTask(BuildContext context, String message) async {
    final remindAt = DateTimeExtractor.extract(message);

    if (remindAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please provide a valid date and time")),
      );
      return;
    }

    if (remindAt.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Reminder time must be in the future")),
      );
      return;
    }

    final task = Task()
      ..title = message
      ..remindAt = remindAt
      ..description = "Created manually"
      ..source = "manual";

    // 🔹 Save in local DB
    await taskRepo.saveTask(task);

    // 🔹 Save in Firestore

    final token = await FirebaseMessaging.instance.getToken();

    await NotificationHelper.saveTaskToFirestore(
      title: task.title,
      description: task.description ?? "",
      remindAt: task.remindAt!, // ✅ DateTime
      fcmToken: token ?? "",
    );




    print('Task remindAt: ${task.remindAt}');

    // 🔹 Schedule local notification
    await NotificationHelper.scheduleNotification(
      id: task.id ?? DateTime.now().millisecondsSinceEpoch,
      title: "Reminder: ${task.title}",
      body: task.description ?? "",
      scheduledDate: task.remindAt!,
    );

    // 🔹 Schedule AlarmManager for background
    await AndroidAlarmManager.oneShotAt(
      task.remindAt!,
      task.id ?? DateTime.now().millisecondsSinceEpoch,
      alarmCallback,
      exact: true,
      wakeup: true,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Task saved successfully")),
    );

    print('✅ Scheduled notification & saved to Firestore: ${task.title} at ${task.remindAt}');
  }


  Future<void> sendMessage() async {
    final input = textController.text.trim();
    if (input.isEmpty) return;

    state = state.copyWith(
      messages: [
        ...state.messages,
        ChatMessage(text: input, isUser: true, time: DateTime.now()),
      ],
    );

    textController.clear();

    final aiResponse = await _openAI.ask(input);

    state = state.copyWith(
      messages: [
        ...state.messages,
        ChatMessage(text: aiResponse, isUser: false, time: DateTime.now()),
      ],
    );
  }

  Future<void> onTickPressed(BuildContext context) async {
    final input = textController.text.trim();
    if (input.isEmpty) return;

    await tryManualSaveTask(context, input);
  }

  Future<void> handleSendPressed() async {
    final input = textController.text.trim();
    if (input.isEmpty) return;

    await tryAutoSaveTask(input);
    await sendMessage();
  }


}