import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/soft_icon_tile.dart';
import '../../domain/entities/transaction.dart';

/// A single statement line: category icon, title/subtitle and signed amount.
class TransactionRow extends StatelessWidget {
  const TransactionRow({super.key, required this.entry});

  final TransactionEntry entry;

  @override
  Widget build(BuildContext context) {
    final credit = entry.isCredit;
    final color = credit ? AppColors.green : AppColors.red;
    final icon = credit ? AppIcons.arrowDown : AppIcons.arrowUp;
    final subtitleParts = <String>[
      if (entry.description != null && entry.description!.isNotEmpty)
        entry.description!,
      if (entry.createdAt != null) Dates.time(entry.createdAt!),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          SoftIconTile(
            size: 40,
            radius: 12,
            background: credit ? AppColors.greenTint : AppColors.redTint,
            child: AppIcon(icon, size: 18, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.category.label,
                    style: AppTypography.bodySm
                        .copyWith(fontWeight: AppTypography.bold)),
                if (subtitleParts.isNotEmpty)
                  Text(subtitleParts.join(' · '),
                      style: AppTypography.bodySm.copyWith(
                          color: AppColors.ink500, fontSize: 12)),
              ],
            ),
          ),
          Text(Money.formatSigned(entry.signedCents),
              style: AppTypography.h3.copyWith(fontSize: 15, color: color)),
        ],
      ),
    );
  }
}
