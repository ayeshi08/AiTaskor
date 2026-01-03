import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/models/task.dart';

class TaskTile extends ConsumerWidget {
  final Task task;
  final int index;
  final VoidCallback? onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.index,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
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

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Task ${index + 1}", style: taskNumberFont),
          SizedBox(height: verticalPadding / 2),
          Text(task.title, style: taskTitleFont),
          if (task.description != null && task.description!.isNotEmpty) ...[
            SizedBox(height: verticalPadding / 2),
            Text(task.description!, style: taskDescFont),
          ],
          if (task.remindAt != null) ...[
            SizedBox(height: verticalPadding / 2),
            Text(
              DateFormatter.format(task.remindAt!),
              style: taskDescFont.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
          SizedBox(height: verticalPadding),
          Divider(
            color: theme.brightness == Brightness.dark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
            thickness: 1,
          ),
        ],
      ),
    );
  }
}
