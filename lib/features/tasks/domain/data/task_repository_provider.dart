import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'task_repository.dart';
import '../../infrastructure/isar_service.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final isar = ref.read(isarServiceProvider);
  return TaskRepository(isar);
});
