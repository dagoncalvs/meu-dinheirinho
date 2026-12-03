import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';
import 'app_icon.dart';
import 'soft_icon_tile.dart';

/// Centered loading spinner used while a screen fetches data.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.blue),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(message!,
                style: AppTypography.bodySm.copyWith(color: AppColors.ink500)),
          ],
        ],
      ),
    );
  }
}

/// Centered error state with a retry action.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SoftIconTile(
              size: 72,
              radius: 22,
              background: AppColors.redTint,
              child: AppIcon(AppIcons.alert, size: 34, color: AppColors.red),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Algo deu errado',
                style: AppTypography.h3, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: AppTypography.bodySm.copyWith(color: AppColors.ink500),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xl),
              AppButton.secondary(
                label: 'Tentar novamente',
                onPressed: onRetry,
                expand: false,
                icon: const AppIcon(AppIcons.refresh,
                    size: 18, color: AppColors.blueDark),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
