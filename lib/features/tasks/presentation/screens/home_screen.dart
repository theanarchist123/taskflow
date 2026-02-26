import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/constants/app_spacing.dart';
import 'package:taskflow/core/constants/app_text_styles.dart';
import 'package:taskflow/core/theme/theme_bloc.dart';
import 'package:taskflow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taskflow/features/tasks/domain/entities/task_entity.dart';
import 'package:taskflow/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:taskflow/features/tasks/presentation/widgets/task_card.dart';
import 'package:taskflow/features/tasks/presentation/widgets/shimmer_task_card.dart';
import 'package:taskflow/features/tasks/presentation/widgets/empty_state_widget.dart';
import 'package:taskflow/features/tasks/presentation/widgets/filter_bar.dart';
import 'package:taskflow/features/tasks/presentation/widgets/sort_bottom_sheet.dart';
import 'package:taskflow/features/tasks/presentation/widgets/arc_progress_header.dart';
import 'dart:math' as math;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  bool _fabExpanded = true;
  late AnimationController _fabPulse;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _fabPulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    context.read<TaskBloc>().add(LoadTasksEvent());
  }

  void _onScroll() {
    final shouldExpand = _scrollController.offset < 80;
    if (shouldExpand != _fabExpanded) {
      setState(() => _fabExpanded = shouldExpand);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _fabPulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return BlocListener<TaskBloc, TaskState>(
      listenWhen: (_, s) => s is TaskLoaded && s.lastDeletedTask != null,
      listener: (context, state) {
        if (state is TaskLoaded && state.lastDeletedTask != null) {
          final deleted = state.lastDeletedTask!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Task deleted'),
              backgroundColor: isDark ? AppColors.cardDark : Colors.black87,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              action: SnackBarAction(
                label: 'UNDO',
                textColor: AppColors.primaryLight,
                onPressed: () =>
                    context.read<TaskBloc>().add(UndoDeleteEvent(deleted)),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => context.read<TaskBloc>().add(RefreshTasksEvent()),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(context, isDark, textPrimary),
              SliverToBoxAdapter(
                child: BlocBuilder<TaskBloc, TaskState>(
                  buildWhen: (p, c) => c is TaskLoaded,
                  builder: (context, state) {
                    if (state is TaskLoaded) {
                      final total = state.allTasks.length;
                      final completed = state.allTasks
                          .where((t) => t.status == TaskStatus.completed)
                          .length;
                      return ArcProgressHeader(
                        completed: completed,
                        total: total,
                      );
                    }
                    return const SizedBox(height: 24);
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: FilterBar(
                  onFilter: (f) => context.read<TaskBloc>().add(FilterTasksEvent(f)),
                ),
              ),
              // Gap between filter bar and cards
              const SliverPadding(padding: EdgeInsets.only(top: 12)),
              _buildTaskList(isDark, textPrimary, textSecondary),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
        ),
        floatingActionButton: _buildFAB(context),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, bool isDark, Color textPrimary) {
    final user = (context.read<AuthBloc>().state as AuthAuthenticated?)?.user;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return SliverAppBar(
      floating: true,
      snap: true,
      toolbarHeight: 72,
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      automaticallyImplyLeading: false,
      // No actions, no FlexibleSpaceBar — full control via title
      title: Row(
        children: [
          // Greeting + Name
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting(),
                  style: AppTextStyles.bodySmall(color: textSecondary),
                ),
                Text(
                  user?.name ?? 'Developer',
                  style: AppTextStyles.titleSmall(color: textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Sort
          _IconBtn(
            icon: Icons.sort_rounded,
            onTap: () => _showSortSheet(context),
          ),
          const SizedBox(width: 6),
          // Theme toggle
          _ThemeToggleButton(),
          const SizedBox(width: 6),
          // Avatar / logout
          GestureDetector(
            onTap: () {
              context.read<AuthBloc>().add(LogoutEvent());
              context.go('/auth');
            },
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary.withOpacity(0.15),
              child: Text(
                (user?.name ?? 'D').substring(0, 1).toUpperCase(),
                style: AppTextStyles.labelLarge(color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
      titleSpacing: 20,
    );
  }

  Widget _buildTaskList(bool isDark, Color textPrimary, Color textSecondary) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        if (state is TaskLoading || state is TaskInitial) {
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: ShimmerTaskCard(delay: Duration(milliseconds: i * 100)),
                ),
                childCount: 5,
              ),
            ),
          );
        }

        if (state is TaskError) {
          return SliverFillRemaining(
            child: EmptyStateWidget.error(
              message: state.message,
              onRetry: () => context.read<TaskBloc>().add(LoadTasksEvent()),
            ),
          );
        }

        if (state is TaskLoaded) {
          if (state.tasks.isEmpty) {
            return SliverFillRemaining(
              child: EmptyStateWidget.empty(
                onAdd: () => context.go('/task/new'),
              ),
            );
          }

          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final task = state.tasks[index];
                  final isNew = task.id == state.lastCreatedId;
                  return AnimatedTaskCardEntry(
                    task: task,
                    index: index,
                    highlight: isNew,
                    onDelete: (id) =>
                        context.read<TaskBloc>().add(DeleteTaskEvent(id)),
                    onTap: () => context.push('/task/${task.id}'),
                  );
                },
                childCount: state.tasks.length,
              ),
            ),
          );
        }
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }

  Widget _buildFAB(BuildContext context) {
    return AnimatedBuilder(
      animation: _fabPulse,
      builder: (ctx, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Pulse ring
            if (_fabExpanded)
              Container(
                width: 72 + (_fabPulse.value * 16),
                height: 72 + (_fabPulse.value * 16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.3 - _fabPulse.value * 0.3),
                    width: 2,
                  ),
                ),
              ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: _fabExpanded
                  ? FloatingActionButton.extended(
                      onPressed: () => context.push('/task/new'),
                      backgroundColor: AppColors.primary,
                      icon: const Icon(Icons.add_rounded, color: Colors.white),
                      label: Text('New Task',
                          style: AppTextStyles.labelLarge(color: Colors.white)),
                    )
                  : FloatingActionButton(
                      onPressed: () => context.push('/task/new'),
                      backgroundColor: AppColors.primary,
                      child: const Icon(Icons.add_rounded, color: Colors.white),
                    ),
            ),
          ],
        );
      },
    );
  }

  void _showSortSheet(BuildContext context) {
    final current = (context.read<TaskBloc>().state is TaskLoaded)
        ? (context.read<TaskBloc>().state as TaskLoaded).sort
        : TaskSort.dueDate;
    SortBottomSheet.show(
      context,
      currentSort: current,
      onSort: (s) => context.read<TaskBloc>().add(SortTasksEvent(s)),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning 🌅';
    if (hour < 17) return 'Good afternoon ☀️';
    return 'Good evening 🌙';
  }
}

// Animated entry wrapper
class AnimatedTaskCardEntry extends StatefulWidget {
  final TaskEntity task;
  final int index;
  final bool highlight;
  final void Function(String) onDelete;
  final VoidCallback onTap;

  const AnimatedTaskCardEntry({
    super.key,
    required this.task,
    required this.index,
    required this.highlight,
    required this.onDelete,
    required this.onTap,
  });

  @override
  State<AnimatedTaskCardEntry> createState() => _AnimatedTaskCardEntryState();
}

class _AnimatedTaskCardEntryState extends State<AnimatedTaskCardEntry>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;
  bool _isHighlighted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    // Staggered delay
    Future.delayed(Duration(milliseconds: widget.index * 80), () {
      if (mounted) _controller.forward();
    });

    if (widget.highlight) {
      _isHighlighted = true;
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _isHighlighted = false);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              boxShadow: _isHighlighted
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      )
                    ]
                  : [],
            ),
            child: TaskCard(
              task: widget.task,
              onDelete: widget.onDelete,
              onTap: widget.onTap,
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary.withOpacity(0.1),
        ),
        child: Icon(icon, size: 18,
          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
      ),
    );
  }
}

class _ThemeToggleButton extends StatefulWidget {
  @override
  State<_ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<_ThemeToggleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotateAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _rotateAnim = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        _controller.forward(from: 0);
        context.read<ThemeBloc>().add(ToggleThemeEvent());
      },
      child: AnimatedBuilder(
        animation: _rotateAnim,
        builder: (ctx, child) => Transform.rotate(
          angle: _rotateAnim.value,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withOpacity(0.1),
            ),
            child: Icon(
              isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              size: 18,
              color: isDark ? Colors.amber : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
