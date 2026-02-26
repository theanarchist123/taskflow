import 'package:flutter/material.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/constants/app_spacing.dart';
import 'package:taskflow/core/constants/app_text_styles.dart';
import 'package:taskflow/features/tasks/presentation/bloc/task_bloc.dart';

class FilterBar extends StatefulWidget {
  final void Function(TaskFilter) onFilter;
  const FilterBar({super.key, required this.onFilter});

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  TaskFilter _selected = TaskFilter.all;

  static const _filters = [
    (TaskFilter.all, 'All', Icons.apps_rounded),
    (TaskFilter.pending, 'Pending', Icons.hourglass_empty_rounded),
    (TaskFilter.inProgress, 'In Progress', Icons.sync_rounded),
    (TaskFilter.completed, 'Done', Icons.check_circle_outline_rounded),
    (TaskFilter.overdue, 'Overdue', Icons.warning_amber_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (filter, label, icon) = _filters[i];
          final isSelected = _selected == filter;
          return GestureDetector(
            onTap: () {
              setState(() => _selected = filter);
              widget.onFilter(filter);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 18 : 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.cardDark
                        : AppColors.backgroundLight),
                borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 15,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    child: isSelected
                        ? Row(
                            children: [
                              const SizedBox(width: 6),
                              Text(
                                label,
                                style: AppTextStyles.bodySmall(color: Colors.white).copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
