import 'package:flutter/material.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/constants/app_text_styles.dart';
import 'package:taskflow/features/tasks/presentation/bloc/task_bloc.dart';

class SortBottomSheet {
  static void show(
    BuildContext context, {
    required TaskSort currentSort,
    required void Function(TaskSort) onSort,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _SortSheet(currentSort: currentSort, onSort: onSort),
    );
  }
}

class _SortSheet extends StatelessWidget {
  final TaskSort currentSort;
  final void Function(TaskSort) onSort;

  const _SortSheet({required this.currentSort, required this.onSort});

  static const _options = [
    (TaskSort.dueDate, 'Due Date', Icons.calendar_today_rounded),
    (TaskSort.title, 'Title (A → Z)', Icons.sort_by_alpha_rounded),
    (TaskSort.status, 'Status', Icons.flag_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                'Sort Tasks',
                style: AppTextStyles.titleSmall(
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._options.map((opt) {
            final (sort, label, icon) = opt;
            final isSelected = currentSort == sort;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.12)
                      : (isDark ? AppColors.cardDark : AppColors.backgroundLight),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  size: 20,
                ),
              ),
              title: Text(
                label,
                style: AppTextStyles.bodyMedium(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                ).copyWith(fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check_rounded, color: AppColors.primary, size: 20)
                  : null,
              onTap: () {
                onSort(sort);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }
}
