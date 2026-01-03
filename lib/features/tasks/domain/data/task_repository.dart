import '../../infrastructure/isar_service.dart';
import '../models/task.dart';

class TaskRepository {
  final IsarService _isar;

  TaskRepository(this._isar);

  Future<void> saveTask(Task task) async {
    await _isar.addTask(task);
  }
}
