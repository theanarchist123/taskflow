import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:taskflow/core/constants/app_colors.dart';
import 'package:taskflow/core/constants/app_spacing.dart';

class ShimmerTaskCard extends StatefulWidget {
  final Duration delay;
  const ShimmerTaskCard({super.key, this.delay = Duration.zero});

  @override
  State<ShimmerTaskCard> createState() => _ShimmerTaskCardState();
}

class _ShimmerTaskCardState extends State<ShimmerTaskCard> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF2A2A40) : const Color(0xFFE8E8F0);
    final highlightColor = isDark ? const Color(0xFF3A3A55) : const Color(0xFFF5F5FF);

    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: Container(
          height: 90,
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          ),
          child: Row(
            children: [
              Container(
                width: 5,
                height: 90,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppSpacing.cardRadius),
                    bottomLeft: Radius.circular(AppSpacing.cardRadius),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 14, width: double.infinity, color: baseColor),
                      const SizedBox(height: 8),
                      Container(height: 11, width: 180, color: baseColor),
                      const SizedBox(height: 12),
                      Container(height: 10, width: 100, color: baseColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}
