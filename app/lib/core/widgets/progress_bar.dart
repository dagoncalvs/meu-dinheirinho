import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Rounded progress bar. Fill is a blue→teal gradient, or solid green once
/// [value] reaches 1.0 (goal complete).
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 8,
  });

  /// 0.0 – 1.0.
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final complete = clamped >= 1.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Stack(
        children: [
          Container(height: height, color: AppColors.line),
          FractionallySizedBox(
            widthFactor: clamped == 0 ? 0.001 : clamped,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: complete
                    ? null
                    : const LinearGradient(
                        colors: [AppColors.blue, AppColors.teal],
                      ),
                color: complete ? AppColors.green : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
