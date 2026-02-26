import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/constants/app_spacing.dart';
import 'package:taskflow/core/constants/app_text_styles.dart';
import 'package:taskflow/features/tasks/domain/entities/task_entity.dart';

class TaskCard extends StatefulWidget {
  final TaskEntity task;
  final VoidCallback onTap;
  final void Function(String) onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDelete,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  double _tiltX = 0.0;
  double _tiltY = 0.0;
  bool _isBeingDeleted = false;
  double _height = 1.0;

  Color get _statusColor {
    if (widget.task.isOverdue) return AppColors.overdue;
    switch (widget.task.status) {
      case TaskStatus.completed:
        return AppColors.completed;
      case TaskStatus.inProgress:
        return AppColors.inProgress;
      case TaskStatus.pending:
      default:
        return AppColors.pending;
    }
  }

  String get _statusLabel {
    if (widget.task.isOverdue) return 'Overdue';
    switch (widget.task.status) {
      case TaskStatus.completed:
        return 'Done';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.pending:
      default:
        return 'Pending';
    }
  }

  String get _dueDateLabel {
    if (widget.task.status == TaskStatus.completed) return 'Completed ✓';
    final now = DateTime.now();
    final diff = widget.task.dueDate.difference(now).inDays;
    if (diff < 0) return 'Overdue by ${(-diff)} day(s)';
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    return 'Due in $diff days';
  }

  Color get _dueDateColor {
    if (widget.task.status == TaskStatus.completed) return AppColors.completed;
    return _statusColor;
  }

  IconData get _dueDateIcon {
    if (widget.task.status == TaskStatus.completed) return Icons.check_circle_outline_rounded;
    if (widget.task.isOverdue) return Icons.warning_amber_rounded;
    return Icons.schedule_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: ValueKey(widget.task.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        setState(() => _isBeingDeleted = true);
        await Future.delayed(const Duration(milliseconds: 200));
        return true;
      },
      onDismissed: (_) => widget.onDelete(widget.task.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              AppColors.overdue.withOpacity(0.1),
              AppColors.overdue,
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
            const SizedBox(height: 4),
            Text('Delete', style: AppTextStyles.caption(color: Colors.white)),
          ],
        ),
      ),
      child: GestureDetector(
        onTap: widget.onTap,
        onPanUpdate: (details) {
          setState(() {
            _tiltY = (details.localPosition.dx / 200 - 0.5) * 0.08;
            _tiltX = -(details.localPosition.dy / 100 - 0.5) * 0.04;
          });
        },
        onPanEnd: (_) => setState(() {
          _tiltX = 0;
          _tiltY = 0;
        }),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(_tiltX)
            ..rotateY(_tiltY),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.cardLight,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              boxShadow: [
                BoxShadow(
                  color: _statusColor.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Left status stripe
                Container(
                  width: 5,
                  height: 90,
                  decoration: BoxDecoration(
                    color: _statusColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppSpacing.cardRadius),
                      bottomLeft: Radius.circular(AppSpacing.cardRadius),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.task.title,
                                style: AppTextStyles.titleSmall(
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ).copyWith(
                                  decoration: widget.task.status == TaskStatus.completed
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StatusBadge(color: _statusColor, label: _statusLabel),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.task.description,
                          style: AppTextStyles.bodySmall(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              _dueDateIcon,
                              size: 13,
                              color: _dueDateColor.withOpacity(0.85),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _dueDateLabel,
                              style: AppTextStyles.caption(color: _dueDateColor),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  size: 20,
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final Color color;
  final String label;
  const _StatusBadge({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption(color: color).copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
