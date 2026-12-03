import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/color_hex.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/child.dart';

/// Selectable row of child avatars used by the task and goal forms.
class ChildAvatarPicker extends StatelessWidget {
  const ChildAvatarPicker({
    super.key,
    required this.children,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Child> children;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return Text('Nenhuma criança cadastrada.',
          style: AppTypography.bodySm.copyWith(color: AppColors.ink500));
    }
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        for (final c in children)
          GestureDetector(
            onTap: () => onSelected(c.id),
            child: Opacity(
              opacity: (selectedId == null || selectedId == c.id) ? 1 : 0.55,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: selectedId == c.id
                          ? Border.all(color: AppColors.blue, width: 3)
                          : null,
                    ),
                    child: AppAvatar(
                      name: c.name,
                      size: 52,
                      radius: 15,
                      color: hexToColor(c.avatarColorHex,
                          fallback: AppColors.avatarColor(c.name)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 60,
                    child: Text(c.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
