import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum StatusBadgeVariant { success, warning, danger, info, purple, neutral }

/// Badge status reusable (Tersedia/Menipis/Habis, Sesuai/Kurang/Lebih, Role, ED).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.variant = StatusBadgeVariant.neutral,
    this.icon,
  });

  factory StatusBadge.fromStokStatus(String status) {
    return switch (status.toLowerCase()) {
      'tersedia' => const StatusBadge(
          label: 'Tersedia',
          variant: StatusBadgeVariant.success,
        ),
      'menipis' => const StatusBadge(
          label: 'Menipis',
          variant: StatusBadgeVariant.warning,
        ),
      'habis' => const StatusBadge(
          label: 'Habis',
          variant: StatusBadgeVariant.danger,
        ),
      _ => StatusBadge(label: status),
    };
  }

  factory StatusBadge.fromOpnameStatus(String status) {
    return switch (status.toLowerCase()) {
      'sesuai' => const StatusBadge(
          label: 'Sesuai',
          variant: StatusBadgeVariant.success,
        ),
      'kurang' => const StatusBadge(
          label: 'Kurang',
          variant: StatusBadgeVariant.danger,
        ),
      'lebih' => const StatusBadge(
          label: 'Lebih',
          variant: StatusBadgeVariant.warning,
        ),
      _ => StatusBadge(label: status),
    };
  }

  final String label;
  final StatusBadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = switch (variant) {
      StatusBadgeVariant.success => AppColors.successText,
      StatusBadgeVariant.warning => AppColors.warningText,
      StatusBadgeVariant.danger => AppColors.dangerText,
      StatusBadgeVariant.info => AppColors.infoText,
      StatusBadgeVariant.purple => AppColors.primary,
      StatusBadgeVariant.neutral => AppColors.textSecondary,
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}
