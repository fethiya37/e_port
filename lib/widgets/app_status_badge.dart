import 'package:flutter/material.dart';

import '../core/theme.dart';

enum AppStatus { success, warning, danger, info, neutral }

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    this.status = AppStatus.info,
    this.icon,
    this.fontSize,
  });

  final String label;
  final AppStatus status;
  final IconData? icon;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (status) {
      AppStatus.success => (AppColors.success, AppColors.successLight),
      AppStatus.warning => (AppColors.warning, AppColors.warningLight),
      AppStatus.danger => (AppColors.danger, AppColors.dangerLight),
      AppStatus.info => (AppColors.primaryDark, AppColors.primaryLight),
      AppStatus.neutral => (AppColors.textSecondary, AppColors.background),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                fontSize: fontSize,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
