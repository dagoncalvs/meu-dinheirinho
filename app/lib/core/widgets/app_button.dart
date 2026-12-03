import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Visual variants for [AppButton].
enum AppButtonVariant { primary, secondary, text, destructive }

/// The single button component of the design system.
///
/// - primary: blue fill, white text, soft glow.
/// - secondary: light-blue tint fill, dark-blue text.
/// - text: no fill, blue text.
/// - destructive: red fill, white text.
///
/// Set [onPressed] to null to render the disabled state.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.text;

  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.destructive;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final Widget? icon;
  final bool loading;
  final bool expand;

  bool get _disabled => onPressed == null || loading;

  @override
  Widget build(BuildContext context) {
    final isText = variant == AppButtonVariant.text;
    final (bg, fg, shadow) = _colors();

    final child = AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      child: loading
          ? SizedBox(
              key: const ValueKey('loading'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[icon!, const SizedBox(width: 8)],
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.button.copyWith(color: fg),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: label,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            boxShadow: shadow,
          ),
          child: InkWell(
            onTap: _disabled ? null : onPressed,
            child: Container(
              width: expand ? double.infinity : null,
              padding: EdgeInsets.symmetric(
                vertical: isText ? AppSpacing.sm : 17,
                horizontal: isText ? AppSpacing.md : AppSpacing.xl,
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  (Color, Color, List<BoxShadow>) _colors() {
    if (_disabled && !loading) {
      // Disabled visual (except while loading, which keeps the variant color).
      if (variant == AppButtonVariant.text) {
        return (Colors.transparent, AppColors.ink400, const <BoxShadow>[]);
      }
      return (AppColors.line, const Color(0xFFA7B2C2), const <BoxShadow>[]);
    }
    return switch (variant) {
      AppButtonVariant.primary => (
          AppColors.blue,
          Colors.white,
          AppShadows.primaryButton,
        ),
      AppButtonVariant.secondary => (
          AppColors.blueTint,
          AppColors.blueDark,
          const <BoxShadow>[],
        ),
      AppButtonVariant.text => (
          Colors.transparent,
          AppColors.blue,
          const <BoxShadow>[],
        ),
      AppButtonVariant.destructive => (
          AppColors.red,
          Colors.white,
          const <BoxShadow>[],
        ),
    };
  }
}
