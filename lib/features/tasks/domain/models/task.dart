// lib/features/tasks/domain/models/task.dart
import 'package:isar/isar.dart';

part 'task.g.dart';  // <-- required

@collection
class Task {
  Id id = Isar.autoIncrement;

  late String title;
  String? description;
  String? source;
  DateTime? dueTime;
  DateTime? remindAt;

}
