import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/child.dart';

/// Horizontal row of selectable child chips used at the top of the Tasks and
/// Goals tabs. The selected chip is filled blue.
class ChildSelector extends StatelessWidget {
  const ChildSelector({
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
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final child = children[i];
          final selected = child.id == selectedId;
          return GestureDetector(
            onTap: () => onSelected(child.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.blue : const Color(0xFFEEF1F7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                child.name,
                style: AppTypography.bodySm.copyWith(
                  color: selected ? Colors.white : AppColors.ink700,
                  fontWeight: AppTypography.extraBold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
