import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../domain/models/task.dart';
final isarServiceProvider = Provider<IsarService>((ref) {
  return IsarService();
});

class IsarService {
  static Isar? _db;
  static Future<void>? _openFuture;

  IsarService() {
    _openFuture ??= _openDb();
  }

  static Future<void> _openDb() async {
    // ✅ If already opened, DO NOTHING
    if (_db != null || Isar.getInstance() != null) {
      _db = Isar.getInstance();
      return;
    }

    final dir = await getApplicationDocumentsDirectory();

    _db = await Isar.open(
      [TaskSchema],
      directory: dir.path,
      inspector: true,
    );
  }

  Future<Isar> get db async {
    await _openFuture;
    return _db!;
  }

  IsarCollection<Task> get tasks {
    if (_db == null) {
      throw Exception("Database not opened yet!");
    }
    return _db!.collection<Task>();
  }

  Future<void> addTask(Task task) async {
    final isar = await db;
    await isar.writeTxn(() => isar.tasks.put(task));
  }

  Future<List<Task>> getTasks() async {
    final isar = await db;
    return await isar.tasks.where().findAll();
  }
  Future<void> deleteTask(Task task) async {
    final isar = await db;
    await isar.writeTxn(() => isar.tasks.delete(task.id!));
  }

}

