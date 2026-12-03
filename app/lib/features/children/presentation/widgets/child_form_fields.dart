import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';

/// Campos que descrevem uma criança. Vivem fora das telas porque são usados
/// em dois lugares: o formulário de criança e o passo correspondente do
/// onboarding.

/// Data de nascimento. Só exibe e abre o seletor — quem guarda é a tela.
class BirthDateField extends StatelessWidget {
  const BirthDateField({
    super.key,
    required this.date,
    required this.onTap,
    this.label = 'Data de nascimento',
    this.errorText,
  });

  final DateTime? date;
  final VoidCallback onTap;
  final String label;

  /// O back-end exige a data: sem ela a criação falha com um genérico
  /// "Dados de entrada inválidos". O erro é dito aqui, no campo que falta.
  final String? errorText;

  String get _texto {
    final d = date;
    if (d == null) return 'Selecionar data';
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  /// Abre o seletor com as mesmas bordas em toda parte: até 18 anos atrás, e
  /// nunca no futuro.
  static Future<DateTime?> escolher(BuildContext context, DateTime? atual) {
    final hoje = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: atual ?? DateTime(hoje.year - 7, hoje.month, hoje.day),
      firstDate: DateTime(hoje.year - 18),
      lastDate: hoje,
      helpText: 'Data de nascimento',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.fieldLabel),
        const SizedBox(height: 7),
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: errorText == null ? AppColors.line : AppColors.red,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _texto,
                    style: AppTypography.body.copyWith(
                      fontSize: 15,
                      color: date == null ? AppColors.ink400 : AppColors.ink900,
                    ),
                  ),
                ),
                const AppIcon(AppIcons.calendar,
                    size: 20, color: AppColors.ink400),
              ],
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(errorText!,
              style: AppTypography.bodySm
                  .copyWith(fontSize: 12, color: AppColors.red)),
        ],
      ],
    );
  }
}

/// Seletor da cor do avatar. A cor escolhida também é a que a criança vê como
/// tema do cofrinho, então as opções são as mesmas cinco do dispositivo mais
/// o verde.
class AvatarColorPicker extends StatelessWidget {
  const AvatarColorPicker({
    super.key,
    required this.selected,
    required this.onSelect,
    this.label = 'Cor do avatar',
  });

  static const swatches = <Color>[
    AppColors.teal,
    AppColors.blue,
    AppColors.amber,
    Color(0xFF7C5CFF),
    AppColors.coral,
    AppColors.green,
  ];

  final Color selected;
  final ValueChanged<Color> onSelect;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.fieldLabel),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final c in swatches)
              _Swatch(
                color: c,
                selected: c.toARGB32() == selected.toARGB32(),
                onTap: () => onSelect(c),
              ),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: selected ? Border.all(color: Colors.white, width: 3) : null,
          boxShadow: selected
              ? [
                  BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 0,
                      spreadRadius: 2),
                ]
              : null,
        ),
        child: selected
            ? const AppIcon(AppIcons.check, size: 20, color: Colors.white)
            : null,
      ),
    );
  }
}

/// `#RRGGBB` a partir de uma Color — o formato que o back-end guarda.
String colorToHex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
