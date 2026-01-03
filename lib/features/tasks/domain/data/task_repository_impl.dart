import 'package:gen_taskor/features/tasks/domain/data/task_repository.dart';

import '../models/task.dart';

class TaskRepositoryImpl implements TaskRepository {
  @override
  Future<void> saveTask(Task task) async {
    // For now local list / Isar later
    print("Task Saved: ${task.title}");
  }
}
