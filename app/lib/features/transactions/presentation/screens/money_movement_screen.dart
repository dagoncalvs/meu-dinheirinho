import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/color_hex.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/money_field.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../domain/repositories/transactions_repository.dart';
import '../../domain/usecases/transactions_usecases.dart';
import '../providers/transactions_providers.dart';

enum MovementMode { deposit, expense }

/// Shared deposit / expense flow. Expense enforces the no-negative-balance
/// domain rule and shows the "Valor maior que o saldo disponível" error state.
class MoneyMovementScreen extends ConsumerStatefulWidget {
  const MoneyMovementScreen({
    super.key,
    required this.mode,
    required this.child,
  });

  final MovementMode mode;
  final Child child;

  bool get isDeposit => mode == MovementMode.deposit;

  @override
  ConsumerState<MoneyMovementScreen> createState() =>
      _MoneyMovementScreenState();
}

class _MoneyMovementScreenState extends ConsumerState<MoneyMovementScreen> {
  final _amount = TextEditingController();
  final _description = TextEditingController();
  int _cents = 0;
  bool _submitting = false;

  static const _quickValues = [500, 1000, 2000, 5000];

  Color get _accent => widget.isDeposit ? AppColors.green : AppColors.red;

  bool get _overBalance =>
      !widget.isDeposit && _cents > widget.child.balanceCents;

  bool get _canConfirm => _cents > 0 && !_overBalance && !_submitting;

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  void _setQuick(int cents) {
    setState(() {
      _cents = cents;
      _amount.text = Money.format(cents, withSymbol: false);
    });
  }

  Future<void> _confirm() async {
    if (!_canConfirm) return;
    setState(() => _submitting = true);
    final desc = _description.text.trim();

    final result = widget.isDeposit
        ? await ref.read(depositUseCaseProvider)(
            MoneyMovementParams(
              childId: widget.child.id,
              amountCents: _cents,
              description: desc.isEmpty ? null : desc,
            ),
          )
        : await ref.read(registerExpenseUseCaseProvider)(
            RegisterExpenseParams(
              childId: widget.child.id,
              amountCents: _cents,
              currentBalanceCents: widget.child.balanceCents,
              description: desc.isEmpty ? null : desc,
            ),
          );

    if (!mounted) return;
    setState(() => _submitting = false);
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.read(childrenListProvider.notifier).refresh();
        ref.invalidate(childDetailProvider(widget.child.id));
        _invalidateStatements();
        AppFeedback.showSuccess(
          context,
          widget.isDeposit
              ? 'Depósito de ${Money.format(_cents)} confirmado'
              : 'Gasto de ${Money.format(_cents)} registrado',
        );
        context.pop();
      },
    );
  }

  void _invalidateStatements() {
    for (final p in TransactionPeriod.values) {
      ref.invalidate(transactionsProvider((childId: widget.child.id, period: p)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final title = widget.isDeposit ? 'Depositar' : 'Registrar gasto';
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const AppIcon(AppIcons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(title),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  children: [
                    _ChildBanner(
                      child: child,
                      label: widget.isDeposit ? 'Depositar para' : 'Gasto de',
                      background: widget.isDeposit
                          ? AppColors.greenTint
                          : AppColors.redTint,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Text(
                      widget.isDeposit ? 'Valor do depósito' : 'Valor do gasto',
                      style: AppTypography.bodySm
                          .copyWith(color: AppColors.ink500),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    BigMoneyField(
                      controller: _amount,
                      accentColor: _accent,
                      onChanged: (c) => setState(() => _cents = c),
                    ),
                    if (_overBalance) ...[
                      const SizedBox(height: AppSpacing.md),
                      _ErrorAlert(),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final v in _quickValues)
                          _QuickChip(
                            label: Money.format(v),
                            selected: _cents == v,
                            onTap: () => _setQuick(v),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      label: 'Descrição (opcional)',
                      controller: _description,
                      hint: widget.isDeposit ? 'Ex.: Mesada semanal' : 'Ex.: Figurinhas',
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ],
                ),
              ),
            ),
            _BottomBar(
              label: widget.isDeposit ? 'Confirmar depósito' : 'Confirmar gasto',
              accent: _accent,
              enabled: _canConfirm,
              loading: _submitting,
              caption: widget.isDeposit
                  ? null
                  : 'O gasto não pode deixar o saldo negativo.',
              onPressed: _confirm,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChildBanner extends StatelessWidget {
  const _ChildBanner({
    required this.child,
    required this.label,
    required this.background,
  });

  final Child child;
  final String label;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          AppAvatar(
            name: child.name,
            size: 44,
            radius: 13,
            color: hexToColor(child.avatarColorHex,
                fallback: AppColors.avatarColor(child.name)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: AppTypography.bodySm.copyWith(
                        color: AppColors.ink500, fontSize: 12)),
                Text('${child.name} · saldo ${Money.format(child.balanceCents)}',
                    style: AppTypography.bodySm
                        .copyWith(fontWeight: AppTypography.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorAlert extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.redTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppIcon(AppIcons.alert, size: 18, color: AppColors.red),
          const SizedBox(width: AppSpacing.sm),
          Text('Valor maior que o saldo disponível',
              style: AppTypography.bodySm.copyWith(
                  color: AppColors.red, fontWeight: AppTypography.bold)),
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.blue : const Color(0xFFEEF1F7),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label,
            style: AppTypography.bodySm.copyWith(
              color: selected ? Colors.white : AppColors.ink700,
              fontWeight: AppTypography.extraBold,
            )),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.label,
    required this.accent,
    required this.enabled,
    required this.loading,
    required this.onPressed,
    this.caption,
  });

  final String label;
  final Color accent;
  final bool enabled;
  final bool loading;
  final VoidCallback onPressed;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: enabled ? accent : AppColors.line,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: enabled ? onPressed : null,
              borderRadius: BorderRadius.circular(15),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 17),
                alignment: Alignment.center,
                child: loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colors.white),
                      )
                    : Text(label,
                        style: AppTypography.button.copyWith(
                            color: enabled
                                ? Colors.white
                                : const Color(0xFFA7B2C2))),
              ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(caption!,
                style: AppTypography.bodySm
                    .copyWith(color: AppColors.ink500, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
