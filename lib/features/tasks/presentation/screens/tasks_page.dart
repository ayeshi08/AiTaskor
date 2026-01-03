import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gen_taskor/features/tasks/domain/models/task.dart';
import 'package:gen_taskor/features/tasks/infrastructure/isar_service.dart';
import 'package:isar/isar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../widget/task_tile.dart';

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isarService = ref.watch(isarServiceProvider);
    final theme = Theme.of(context);

    // Screen size for responsive layout
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final horizontalPadding = screenWidth * 0.03;
    final verticalPadding = screenHeight * 0.01;
    final taskNumberFont = AppTextStyles.featureSubtitle.copyWith(
      fontSize: screenWidth * 0.035,
      color: theme.brightness == Brightness.dark
          ? AppColors.textSecondaryDark
          : AppColors.textSecondaryLight,
    );
    final taskTitleFont = AppTextStyles.featureTitle.copyWith(
      fontSize: screenWidth * 0.045,
      color: theme.brightness == Brightness.dark
          ? AppColors.textPrimaryDark
          : AppColors.textPrimaryLight,
    );
    final taskDescFont = AppTextStyles.smallInfo.copyWith(
      fontSize: screenWidth * 0.038,
      color: theme.brightness == Brightness.dark
          ? AppColors.textSecondaryDark
          : AppColors.textSecondaryLight,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Tasks",
          style: theme.textTheme.displayMedium?.copyWith(fontSize: screenWidth * 0.05),
        ),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 1,
        iconTheme: IconThemeData(
          color: theme.brightness == Brightness.dark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
      body: StreamBuilder<List<Task>>(
        // Real-time updates
        stream: isarService.tasks.where().watch(fireImmediately: true),
        builder: (context, snapshot) {
          debugPrint("Tasks snapshot length: ${snapshot.data?.length}");
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = snapshot.data!;

          if (tasks.isEmpty) {
            return Center(
              child: Text(
                "No tasks found",
                style: AppTextStyles.featureTitle.copyWith(
                  fontSize: screenWidth * 0.045,
                  color: theme.brightness == Brightness.dark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];

              //
              return Dismissible(
                key: ValueKey(task.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) async {
                  await isarService.deleteTask(task);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Task '${task.title}' deleted!", style: AppTextStyles.featureSubtitle),
                    ),
                  );
                },
                child: TaskTile(
                  task: task,
                  index: index,
                ),
              );

            },
          );
        },
      ),
    );
  }
}
