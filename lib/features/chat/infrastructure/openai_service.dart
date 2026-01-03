// import 'dart:io';
//
// import 'package:dart_openai/dart_openai.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// final openAIServiceProvider = Provider<OpenAIService>((ref) => OpenAIService());
//
// class OpenAIService {
//   OpenAIService() {
//     OpenAI.apiKey = "YOUR_API_KEY";
//   }
//
//   Future<String> ask(String input) async {
//     final userMessage = OpenAIChatCompletionChoiceMessageModel(
//       role: OpenAIChatMessageRole.user,
//       content: [
//         OpenAIChatCompletionChoiceMessageContentItemModel.text(input),
//       ],
//     );
//
//     final response = await OpenAI.instance.chat.create(
//       model: "gpt-3.5-turbo", // or your chosen model
//       messages: [userMessage],
//     );
//
//     final contentItems = response.choices.first.message.content;
//
//     if (contentItems == null || contentItems.isEmpty) {
//       return "";  // or handle no content
//     }
//
//     // Here we join all text parts (usually there's just one)
//     final returnText = contentItems
//         .map((item) => item.text)
//         .where((text) => text != null)
//         .join();
//
//     return returnText;
//   }
//   Future<String> askWithImage(File image) async {
//     // Implement your OpenAI Vision API call here
//     // For now, just return a placeholder text
//     return "This is where AI analysis of the image will appear.";
//   }
//   Future<Map<String, dynamic>> extractTask(String input) async {
//     // For now, just return the text as the title
//     return {
//       "title": input,
//       "description": null,
//       "dueDate": null,
//     };
//   }
//
// }
import 'dart:io';

import 'package:dart_openai/dart_openai.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final openAIServiceProvider =
Provider<OpenAIService>((ref) => OpenAIService());

class OpenAIService {
  /// 🔁 Change this to false when you add a real API key + billing
  static const bool useMock = true;

  OpenAIService() {
    if (!useMock) {
      OpenAI.apiKey = "YOUR_API_KEY"; // add real key later
    }
  }

  Future<String> ask(String input) async {
    /// ✅ MOCK MODE (FREE TESTING)
    if (useMock) {
      await Future.delayed(const Duration(seconds: 1));
      return "Mock AI reply for: \"$input\"";
    }

    /// 🔴 REAL OPENAI CALL (paid)
    final userMessage = OpenAIChatCompletionChoiceMessageModel(
      role: OpenAIChatMessageRole.user,
      content: [
        OpenAIChatCompletionChoiceMessageContentItemModel.text(input),
      ],
    );

    final response = await OpenAI.instance.chat.create(
      model: "gpt-3.5-turbo",
      messages: [userMessage],
    );

    final contentItems = response.choices.first.message.content;

    if (contentItems == null || contentItems.isEmpty) {
      return "";
    }

    return contentItems
        .map((item) => item.text)
        .whereType<String>()
        .join();
  }

  Future<String> askWithImage(File image) async {
    if (useMock) {
      await Future.delayed(const Duration(seconds: 1));
      return "Mock image analysis result";
    }

    // 🔴 Real Vision API call later
    return "";
  }

  Future<Map<String, dynamic>> extractTask(String input) async {
    if (useMock) {
      return {
        "title": input,
        "description": "Mock description",
        "dueDate": null,
      };
    }

    // 🔴 Real extraction logic later
    return {};
  }
}
