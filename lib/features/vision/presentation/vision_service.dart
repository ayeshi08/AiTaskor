// import 'dart:convert';
// import 'dart:io';
// import 'package:image_picker/image_picker.dart';
//
// import '../../../services/openai/openai_service.dart';
//
//
//
// class VisionService {
//   final OpenAIService _openAI;
//
//   VisionService(this._openAI);
//
//   Future<String?> pickAndAnalyzeImage() async {
//     final picker = ImagePicker();
//     final image = await picker.pickImage(source: ImageSource.camera);
//     if (image == null) return null;
//
//     final bytes = await File(image.path).readAsBytes();
//     final base64 = base64Encode(bytes);
//
//     return await _openAI.analyzeImage(base64);
//   }
// }
