import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/constants/app_spacing.dart';
import 'package:taskflow/core/constants/app_text_styles.dart';
import 'package:taskflow/features/tasks/domain/entities/task_entity.dart';
import 'package:taskflow/features/tasks/presentation/bloc/task_bloc.dart';

class TaskDetailScreen extends StatefulWidget {
  final String taskId;
  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  TaskEntity? _task;

  @override
  void initState() {
    super.initState();
    final state = context.read<TaskBloc>().state;
    if (state is TaskLoaded) {
      try {
        _task = state.allTasks.firstWhere((t) => t.id == widget.taskId);
      } catch (_) {}
    }
  }

  Color get _statusColor {
    if (_task == null) return AppColors.primary;
    if (_task!.isOverdue) return AppColors.overdue;
    switch (_task!.status) {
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
    if (_task == null) return '';
    if (_task!.isOverdue) return 'Overdue';
    switch (_task!.status) {
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.pending:
      default:
        return 'Pending';
    }
  }

  String get _dueDateLabel {
    if (_task == null) return '';
    final now = DateTime.now();
    final diff = _task!.dueDate.difference(now).inDays;
    if (diff < 0) return 'Overdue by ${(-diff)} day(s)';
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    return 'Due in $diff days';
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.overdue),
            onPressed: () {
              Navigator.pop(context);
              context.read<TaskBloc>().add(DeleteTaskEvent(_task!.id));
              context.go('/home');
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_task == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Task not found')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Gradient header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: _statusColor,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: Colors.white),
                onPressed: () => context.push('/task/${_task!.id}/edit'),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                onPressed: _confirmDelete,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _statusColor.withOpacity(0.8),
                      _statusColor,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            _statusLabel,
                            style: AppTextStyles.caption(color: Colors.white)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _task!.title,
                          style: AppTextStyles.titleLarge(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Body
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Due date countdown chip
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, size: 18, color: _statusColor),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: _statusColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        _dueDateLabel,
                        style: AppTextStyles.bodySmall(color: _statusColor)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('MMM d, yyyy').format(_task!.dueDate),
                      style: AppTextStyles.bodySmall(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Description
                Text(
                  'Description',
                  style: AppTextStyles.titleSmall(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 10),
                SelectableText(
                  _task!.description,
                  style: AppTextStyles.bodyMedium(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 32),

                // Timeline
                Text(
                  'Task Timeline',
                  style: AppTextStyles.titleSmall(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 16),
                _TaskTimeline(task: _task!),
                const SizedBox(height: 40),

                // Edit button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/task/${_task!.id}/edit'),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Edit Task'),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTimeline extends StatelessWidget {
  final TaskEntity task;
  const _TaskTimeline({required this.task});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = [
      (
        'Created',
        DateFormat('MMM d, yyyy').format(task.createdAt),
        Icons.add_circle_outline_rounded,
        true,
      ),
      (
        'In Progress',
        task.status.index >= TaskStatus.inProgress.index ? 'Started' : 'Not started',
        Icons.sync_rounded,
        task.status.index >= TaskStatus.inProgress.index,
      ),
      (
        'Completed',
        task.status == TaskStatus.completed ? 'Done ✓' : 'Pending',
        Icons.check_circle_outline_rounded,
        task.status == TaskStatus.completed,
      ),
    ];

    return Column(
      children: List.generate(steps.length, (i) {
        final (label, sublabel, icon, done) = steps[i];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? AppColors.primary : Colors.transparent,
                    border: Border.all(
                      color: done ? AppColors.primary : AppColors.dividerLight,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 16,
                    color: done
                        ? Colors.white
                        : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                ),
                if (i < steps.length - 1)
                  Container(
                    width: 2,
                    height: 32,
                    color: done ? AppColors.primary.withOpacity(0.4) : AppColors.dividerLight,
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.labelLarge(
                      color: done
                          ? AppColors.primary
                          : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                    ),
                  ),
                  Text(
                    sublabel,
                    style: AppTextStyles.bodySmall(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
