import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';
import 'app_icon.dart';
import 'soft_icon_tile.dart';

/// Success/error feedback SnackBars and destructive confirmation dialogs,
/// styled to match the design system.
abstract final class AppFeedback {
  static void showSuccess(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      _show(context, message,
          icon: AppIcons.check,
          accent: AppColors.green,
          actionLabel: actionLabel,
          onAction: onAction);

  static void showError(BuildContext context, String message) => _show(
        context,
        message,
        icon: AppIcons.alert,
        accent: AppColors.red,
      );

  static void _show(
    BuildContext context,
    String message, {
    required String icon,
    required Color accent,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            SoftIconTile(
              size: 30,
              radius: 9,
              background: accent.withValues(alpha: 0.22),
              child: AppIcon(icon, size: 16, color: accent),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: AppTypography.bodySm.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        action: (actionLabel != null && onAction != null)
            ? SnackBarAction(
                label: actionLabel,
                textColor: const Color(0xFF7DE3AA),
                onPressed: onAction,
              )
            : null,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Shows a centered destructive-confirmation dialog. Resolves to `true`
  /// when the user confirms.
  static Future<bool> confirmDestructive(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Excluir',
    String cancelLabel = 'Cancelar',
    String icon = AppIcons.trash,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x8C0F1526), // rgba(15,21,38,.55)
      builder: (context) => _DestructiveDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        icon: icon,
      ),
    );
    return result ?? false;
  }
}

class _DestructiveDialog extends StatelessWidget {
  const _DestructiveDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.icon,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SoftIconTile(
              size: 60,
              radius: 18,
              background: AppColors.redTint,
              child: AppIcon(icon, size: 28, color: AppColors.red),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title,
                style: AppTypography.h3.copyWith(fontSize: 20),
                textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: AppTypography.bodySm.copyWith(color: AppColors.ink500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton.destructive(
              label: confirmLabel,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: AppSpacing.md),
            _NeutralButton(
              label: cancelLabel,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

/// Neutral (#EEF1F7) cancel button used in dialogs and sheets.
class _NeutralButton extends StatelessWidget {
  const _NeutralButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEEF1F7),
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          alignment: Alignment.center,
          child: Text(label,
              style: AppTypography.button.copyWith(color: AppColors.ink700)),
        ),
      ),
    );
  }
}
