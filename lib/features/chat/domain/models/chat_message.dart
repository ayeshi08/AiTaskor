// import 'dart:io';
// import 'package:isar/isar.dart';
// import 'package:json_annotation/json_annotation.dart';
//
// part 'chat_message.g.dart';  // <-- ADD THIS LINE
//
// @collection
// class ChatMessage {
//   Id id = Isar.autoIncrement;  // If using Isar
//   late String text;
//   bool isUser = true;
//   late DateTime time;
//   File? imageFile;
// }
import 'dart:io';

import 'package:isar/isar.dart';

@collection
class ChatMessage {
  Id id = Isar.autoIncrement;
  late String text;
  bool isUser = true;
  late DateTime time;

  @ignore
  File? imageFile;

  // Add a constructor
  ChatMessage({
    required this.text,
    this.isUser = true,
    required this.time,
    this.imageFile,
  });
}
