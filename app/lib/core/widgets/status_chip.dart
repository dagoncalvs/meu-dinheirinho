import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// A pill status badge (e.g. Pendente / Concluída / Recompensada / Online).
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.dotColor,
  });

  /// Amber "Pendente".
  const StatusChip.pending({super.key, String text = 'Pendente'})
      : label = text,
        background = AppColors.amberTint,
        foreground = AppColors.amberDark,
        dotColor = null;

  /// Green "Concluída".
  const StatusChip.done({super.key, String text = 'Concluída'})
      : label = text,
        background = AppColors.greenTint,
        foreground = AppColors.green,
        dotColor = null;

  /// Blue "Recompensada".
  const StatusChip.rewarded({super.key, String text = 'Recompensada'})
      : label = text,
        background = AppColors.blueTint,
        foreground = AppColors.blueDark,
        dotColor = null;

  /// Teal "Online" with a leading dot.
  const StatusChip.online({super.key, String text = 'Online'})
      : label = text,
        background = AppColors.tealTint,
        foreground = AppColors.tealDark,
        dotColor = AppColors.teal;

  /// Muted "Offline" with a leading dot.
  const StatusChip.offline({super.key, String text = 'Offline'})
      : label = text,
        background = const Color(0xFFEEF1F7),
        foreground = AppColors.ink500,
        dotColor = AppColors.ink400;

  final String label;
  final Color background;
  final Color foreground;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: foreground,
              fontSize: 12,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}
