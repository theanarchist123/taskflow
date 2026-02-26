import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/constants/app_spacing.dart';
import 'package:taskflow/core/constants/app_text_styles.dart';
import 'package:taskflow/features/tasks/domain/entities/task_entity.dart';
import 'package:taskflow/features/tasks/presentation/bloc/task_bloc.dart';

class TaskFormScreen extends StatefulWidget {
  final String? taskId; // null = create, non-null = edit
  const TaskFormScreen({super.key, this.taskId});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  int _currentStep = 0;
  TaskStatus _selectedStatus = TaskStatus.pending;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 3));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  TaskEntity? _editingTask;

  late AnimationController _stepController;
  late Animation<Offset> _stepSlide;

  bool _isLoading = false;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _stepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _stepSlide = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _stepController, curve: Curves.easeOutCubic));
    _stepController.forward();

    // Prefill for edit
    if (widget.taskId != null) {
      final state = context.read<TaskBloc>().state;
      if (state is TaskLoaded) {
        try {
          _editingTask = state.allTasks.firstWhere((t) => t.id == widget.taskId);
          _titleCtrl.text = _editingTask!.title;
          _descCtrl.text = _editingTask!.description;
          _selectedStatus = _editingTask!.status;
          _selectedDate = _editingTask!.dueDate;
          _selectedTime = TimeOfDay.fromDateTime(_editingTask!.dueDate);
          _currentStep = 2; // Jump to review for edit
        } catch (_) {}
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _stepController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    setState(() => _currentStep = step);
    _stepController.forward(from: 0);
  }

  void _submit() async {
    setState(() => _isLoading = true);

    // Combine date + time into a single DateTime
    final combinedDue = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final task = TaskEntity(
      id: _editingTask?.id ?? _uuid.v4(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty
          ? 'No description provided.'
          : _descCtrl.text.trim(),
      status: _selectedStatus,
      dueDate: combinedDue,
      createdAt: _editingTask?.createdAt ?? DateTime.now(),
    );

    if (_editingTask != null) {
      context.read<TaskBloc>().add(UpdateTaskEvent(task));
    } else {
      context.read<TaskBloc>().add(CreateTaskEvent(task));
    }

    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.taskId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Task' : 'New Task',
          style: AppTextStyles.titleMedium(
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          _buildStepIndicator(isDark),
          Expanded(
            child: SlideTransition(
              position: _stepSlide,
              child: _buildStep(isDark),
            ),
          ),
          _buildNavigationButtons(isDark, isEdit),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(bool isDark) {
    const steps = ['Content', 'Details', 'Review'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding, vertical: 16),
      child: Row(
        children: List.generate(steps.length, (i) {
          final isDone = i < _currentStep;
          final isActive = i == _currentStep;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDone || isActive
                          ? AppColors.primary
                          : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                if (i < steps.length - 1) const SizedBox(width: 4),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep(bool isDark) {
    switch (_currentStep) {
      case 0:
        return _buildStep1(isDark);
      case 1:
        return _buildStep2(isDark);
      case 2:
        return _buildStep3(isDark);
      default:
        return const SizedBox.shrink();
    }
  }

  // Step 1: Title + Description
  Widget _buildStep1(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "What's the task?",
              style: AppTextStyles.displayMedium(
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Give your task a title and description.',
              style: AppTextStyles.bodyMedium(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 32),
            TextFormField(
              controller: _titleCtrl,
              autofocus: true,
              style: AppTextStyles.titleSmall(
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
              decoration: const InputDecoration(
                labelText: 'Task Title',
                hintText: 'e.g. Finish project proposal',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              style: AppTextStyles.bodyMedium(
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Add any extra details...',
                prefixIcon: Icon(Icons.notes_rounded),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Step 2: Due Date + Status
  Widget _buildStep2(bool isDark) {
    final textPrimary = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('When & How?', style: AppTextStyles.displayMedium(color: textPrimary)),
          const SizedBox(height: 8),
          Text('Set the due date and current status.', style: AppTextStyles.bodyMedium(color: textSecondary)),
          const SizedBox(height: 32),

          // Date strip
          Text('Due Date', style: AppTextStyles.labelLarge(color: textPrimary)),
          const SizedBox(height: 12),
          SizedBox(
            height: 72,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 14,
              itemBuilder: (ctx, i) {
                final date = DateTime.now().add(Duration(days: i));
                final isSelected = DateFormat('yyyy-MM-dd').format(date) ==
                    DateFormat('yyyy-MM-dd').format(_selectedDate);
                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    width: 56,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : (isDark ? AppColors.cardDark : AppColors.backgroundLight),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('d').format(date),
                          style: AppTextStyles.titleSmall(
                            color: isSelected ? Colors.white : textPrimary,
                          ),
                        ),
                        Text(
                          DateFormat('E').format(date),
                          style: AppTextStyles.caption(
                            color: isSelected ? Colors.white70 : textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Time picker
          Text('Reminder Time', style: AppTextStyles.labelLarge(color: textPrimary)),
          const SizedBox(height: 12),
          // Quick presets row
          Row(
            children: [
              for (final preset in [
                (const TimeOfDay(hour: 9, minute: 0), '9 AM', Icons.wb_sunny_outlined),
                (const TimeOfDay(hour: 12, minute: 0), 'Noon', Icons.lunch_dining_outlined),
                (const TimeOfDay(hour: 18, minute: 0), '6 PM', Icons.wb_twilight_outlined),
                (const TimeOfDay(hour: 22, minute: 0), '10 PM', Icons.nightlight_outlined),
              ])
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTime = preset.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedTime == preset.$1
                            ? AppColors.primary
                            : (isDark ? AppColors.cardDark : AppColors.backgroundLight),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedTime == preset.$1
                              ? AppColors.primary
                              : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            preset.$3,
                            size: 16,
                            color: _selectedTime == preset.$1
                                ? Colors.white
                                : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            preset.$2,
                            style: AppTextStyles.caption(
                              color: _selectedTime == preset.$1
                                  ? Colors.white
                                  : textSecondary,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Custom time tap row
          GestureDetector(
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _selectedTime,
                builder: (ctx, child) => Theme(
                  data: Theme.of(ctx).copyWith(
                    colorScheme: Theme.of(ctx).colorScheme.copyWith(
                      primary: AppColors.primary,
                    ),
                  ),
                  child: child!,
                ),
              );
              if (picked != null) setState(() => _selectedTime = picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.access_time_rounded,
                        color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Custom Time',
                          style: AppTextStyles.bodySmall(color: textSecondary)),
                      Text(
                        _selectedTime.format(context),
                        style: AppTextStyles.titleSmall(color: textPrimary),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right_rounded,
                      color: textSecondary, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Status selector
          Text('Status', style: AppTextStyles.labelLarge(color: textPrimary)),
          const SizedBox(height: 12),
          ...TaskStatus.values.map((status) {
            final isSelected = _selectedStatus == status;
            final (label, icon, color) = switch (status) {
              TaskStatus.pending => ('Pending', Icons.hourglass_empty_rounded, AppColors.pending),
              TaskStatus.inProgress => ('In Progress', Icons.sync_rounded, AppColors.inProgress),
              TaskStatus.completed => ('Completed', Icons.check_circle_outline_rounded, AppColors.completed),
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () => setState(() => _selectedStatus = status),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withOpacity(0.12) : (isDark ? AppColors.cardDark : AppColors.backgroundLight),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? color : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: isSelected ? color : textSecondary, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        label,
                        style: AppTextStyles.bodyMedium(
                          color: isSelected ? color : textPrimary,
                        ).copyWith(fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400),
                      ),
                      const Spacer(),
                      if (isSelected) Icon(Icons.check_rounded, color: color, size: 18),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // Step 3: Preview + Save
  Widget _buildStep3(bool isDark) {
    final textPrimary = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final statusColor = switch (_selectedStatus) {
      TaskStatus.pending => AppColors.pending,
      TaskStatus.inProgress => AppColors.inProgress,
      TaskStatus.completed => AppColors.completed,
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Looks good?', style: AppTextStyles.displayMedium(color: textPrimary)),
          const SizedBox(height: 8),
          Text('Review before saving.', style: AppTextStyles.bodyMedium(color: textSecondary)),
          const SizedBox(height: 32),

          // Preview card
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.cardLight,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: statusColor.withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 5,
                  height: 120,
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _titleCtrl.text.isEmpty ? '(No title)' : _titleCtrl.text,
                          style: AppTextStyles.titleSmall(color: textPrimary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _descCtrl.text.isEmpty ? 'No description.' : _descCtrl.text,
                          style: AppTextStyles.bodySmall(color: textSecondary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Text(
                                _selectedStatus == TaskStatus.pending
                                    ? 'Pending'
                                    : _selectedStatus == TaskStatus.inProgress
                                        ? 'In Progress'
                                        : 'Completed',
                                style: AppTextStyles.caption(color: statusColor)
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.calendar_today_rounded, size: 12, color: textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('MMM d, yyyy').format(_selectedDate),
                              style: AppTextStyles.caption(color: textSecondary),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.access_time_rounded, size: 12, color: textSecondary),
                            const SizedBox(width: 2),
                            Text(
                              _selectedTime.format(context),
                              style: AppTextStyles.caption(color: textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(bool isDark, bool isEdit) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _goToStep(_currentStep - 1),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Back'),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _currentStep < 2
                    ? () {
                        if (_currentStep == 0) {
                          if (!(_formKey.currentState?.validate() ?? false)) return;
                        }
                        _goToStep(_currentStep + 1);
                      }
                    : _isLoading
                        ? null
                        : _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(_currentStep < 2
                        ? 'Continue'
                        : (isEdit ? 'Save Changes' : 'Create Task')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
