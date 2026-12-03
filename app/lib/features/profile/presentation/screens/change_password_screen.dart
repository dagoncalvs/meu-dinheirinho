import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscureCurrent = true;
  bool _submitting = false;
  int _strength = 0;
  String? _currentError;
  String? _nextError;
  String? _confirmError;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _currentError = Validators.required(_current.text, field: 'A senha atual');
      _nextError = Validators.password(_next.text);
      _confirmError = Validators.confirmPassword(_confirm.text, _next.text);
    });
    if ([_currentError, _nextError, _confirmError].any((e) => e != null)) return;

    setState(() => _submitting = true);
    final ChangePassword useCase = ref.read(changePasswordUseCaseProvider);
    final result = await useCase(ChangePasswordParams(
      currentPassword: _current.text,
      newPassword: _next.text,
    ));
    if (!mounted) return;
    setState(() => _submitting = false);
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        AppFeedback.showSuccess(context, 'Senha alterada com sucesso');
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const AppIcon(AppIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Alterar senha'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Senha atual',
                controller: _current,
                obscureText: _obscureCurrent,
                errorText: _currentError,
                trailing: GestureDetector(
                  onTap: () =>
                      setState(() => _obscureCurrent = !_obscureCurrent),
                  child: const AppIcon(AppIcons.eye,
                      size: 20, color: AppColors.ink400),
                ),
                onChanged: (_) => setState(() => _currentError = null),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Nova senha',
                controller: _next,
                obscureText: true,
                errorText: _nextError,
                onChanged: (v) => setState(() {
                  _strength = Validators.passwordStrength(v);
                  _nextError = null;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              _StrengthMeter(strength: _strength),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Confirmar nova senha',
                controller: _confirm,
                obscureText: true,
                errorText: _confirmError,
                onChanged: (_) => setState(() => _confirmError = null),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF1F7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const AppIcon(AppIcons.info, size: 18, color: AppColors.ink500),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Use ao menos 8 caracteres, com letras e números.',
                        style: AppTypography.bodySm.copyWith(
                            color: AppColors.ink500, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Salvar nova senha',
                loading: _submitting,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.strength});

  final int strength;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (strength) {
      0 => (AppColors.line, ''),
      1 => (AppColors.red, 'Senha fraca'),
      2 => (AppColors.amber, 'Senha média'),
      3 => (AppColors.green, 'Senha forte'),
      _ => (AppColors.green, 'Senha muito forte'),
    };
    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i < strength ? color : AppColors.line,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          if (i < 3) const SizedBox(width: 6),
        ],
        if (label.isNotEmpty) ...[
          const SizedBox(width: AppSpacing.md),
          Text(label,
              style: AppTypography.bodySm.copyWith(
                  color: color, fontSize: 12, fontWeight: AppTypography.bold)),
        ],
      ],
    );
  }
}
