import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/constants/app_text_styles.dart';

class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final String? buttonLabel;
  final VoidCallback? onAction;

  const EmptyStateWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    this.buttonLabel,
    this.onAction,
  });

  factory EmptyStateWidget.empty({required VoidCallback onAdd}) {
    return EmptyStateWidget(
      title: 'No tasks yet',
      subtitle: 'Greatness starts with the first one.',
      icon: Icons.task_alt_rounded,
      iconColor: AppColors.primary,
      buttonLabel: 'Create Task',
      onAction: onAdd,
    );
  }

  factory EmptyStateWidget.error({
    required String message,
    required VoidCallback onRetry,
  }) {
    return EmptyStateWidget(
      title: 'Something went wrong',
      subtitle: message,
      icon: Icons.wifi_off_rounded,
      iconColor: AppColors.overdue,
      buttonLabel: 'Retry',
      onAction: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: iconColor),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(
                  begin: 0,
                  end: -10,
                  duration: 2000.ms,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: 28),
            Text(
              title,
              style: AppTextStyles.titleMedium(
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: AppTextStyles.bodyMedium(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            if (onAction != null) ...[
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: Icon(
                  icon == Icons.wifi_off_rounded ? Icons.refresh_rounded : Icons.add_rounded,
                  size: 18,
                ),
                label: Text(buttonLabel ?? 'Action'),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(begin: 1.0, end: 1.03, duration: 1200.ms),
            ],
          ],
        ),
      ),
    );
  }
}
