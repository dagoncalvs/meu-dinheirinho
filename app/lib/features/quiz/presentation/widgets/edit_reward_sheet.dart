import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/money_field.dart';

/// Bottom sheet to edit the default quiz reward. Resolves to the new value in
/// centavos, or null if cancelled.
Future<int?> showEditRewardSheet(
  BuildContext context, {
  required int currentCents,
  required String childName,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    barrierColor: const Color(0x800F1526),
    builder: (context) => _EditRewardSheet(
      currentCents: currentCents,
      childName: childName,
    ),
  );
}

class _EditRewardSheet extends StatefulWidget {
  const _EditRewardSheet({required this.currentCents, required this.childName});

  final int currentCents;
  final String childName;

  @override
  State<_EditRewardSheet> createState() => _EditRewardSheetState();
}

class _EditRewardSheetState extends State<_EditRewardSheet> {
  late final TextEditingController _controller;
  late int _cents;

  static const _quick = [50, 100, 150, 200];

  @override
  void initState() {
    super.initState();
    _cents = widget.currentCents;
    _controller = TextEditingController(
      text: widget.currentCents == 0
          ? ''
          : Money.format(widget.currentCents, withSymbol: false),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuick(int cents) {
    setState(() {
      _cents = cents;
      _controller.text = Money.format(cents, withSymbol: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.line,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Recompensa padrão por acerto',
              style: AppTypography.h3, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Aplica-se às perguntas do quiz habilitadas para ${widget.childName}.',
            style: AppTypography.bodySm.copyWith(color: AppColors.ink500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          BigMoneyField(
            controller: _controller,
            accentColor: AppColors.green,
            autofocus: false,
            onChanged: (c) => setState(() => _cents = c),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final v in _quick)
                GestureDetector(
                  onTap: () => _setQuick(v),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(
                      color: _cents == v
                          ? AppColors.blue
                          : const Color(0xFFEEF1F7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(Money.format(v),
                        style: AppTypography.bodySm.copyWith(
                          color: _cents == v ? Colors.white : AppColors.ink700,
                          fontWeight: AppTypography.extraBold,
                        )),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Salvar',
            onPressed:
                _cents > 0 ? () => Navigator.of(context).pop(_cents) : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton.secondary(
            label: 'Cancelar',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
