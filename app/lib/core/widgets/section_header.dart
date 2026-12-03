import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Row with a bold section title and an optional trailing text action
/// (e.g. "Suas crianças" · "Ver todas").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.leadingDotColor,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? leadingDotColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leadingDotColor != null) ...[
          Container(
            width: 8,
            height: 8,
            decoration:
                BoxDecoration(color: leadingDotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: AppTypography.h3.copyWith(fontWeight: AppTypography.black),
          ),
        ),
        if (actionLabel != null && onAction != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Text(
              actionLabel!,
              style: AppTypography.bodySm.copyWith(
                color: AppColors.blue,
                fontWeight: AppTypography.extraBold,
              ),
            ),
          ),
      ],
    );
  }
}
