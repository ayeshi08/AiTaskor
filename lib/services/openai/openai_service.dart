// import 'dart:convert';
// import 'package:openai_dart/openai_dart.dart';
//
// class OpenAIService {
//   final OpenAI _client;
//
//   OpenAIService(String apiKey) : _client = OpenAI(apiKey: apiKey);
//
//   /// Stream chat (for real-time / streaming responses)
//   Stream<String> streamChat(List<ChatCompletionMessage> messages) async* {
//     final response = await _client.chat.createStream(
//       model: "gpt-4o", // or your preferred model
//       messages: messages,
//     );
//
//     await for (final chunk in response.stream) {
//       final choice = chunk.choices.first;
//       final message = choice.message;
//       if (message == null) continue;
//       final content = message.content;
//       if (content == null) continue;
//
//       // Assuming first content part is text
//       final firstPart = content.first;
//       if (firstPart.text != null) {
//         yield firstPart.text!;
//       }
//     }
//   }
//
//   /// Analyze image (send image as base64)
//   Future<String> analyzeImage(String base64Image) async {
//     final response = await _client.chat.create(
//       model: "gpt-4o-mini", // lighter model for image + text
//       messages: [
//         ChatCompletionMessage(
//           role: "user",
//           content: [
//             ChatCompletionMessageContent.image(base64Image, "image/png"),
//             ChatCompletionMessageContent.text("What do you see in this image?")
//           ],
//         ),
//       ],
//     );
//
//     return response.choices.first.message?.content?.first.text ?? "";
//   }
//
//   /// Create embedding vector from text
//   Future<List<double>> createEmbedding(String text) async {
//     final embeddings = await _client.embeddings.create(
//       model: "text-embedding-3-large",
//       input: [text],
//     );
//
//     return embeddings.infrastructure.first.embedding;
//   }
// }
