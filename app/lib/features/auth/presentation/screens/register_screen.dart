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
import '../../../onboarding/presentation/providers/onboarding_controller.dart';
import '../providers/auth_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _accepted = false;
  bool _submitting = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _termsError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _nameError = Validators.required(_name.text, field: 'O nome');
      _emailError = Validators.email(_email.text);
      _passwordError = Validators.password(_password.text);
      _confirmError = Validators.confirmPassword(_confirm.text, _password.text);
      _termsError = _accepted ? null : 'Aceite os termos para continuar.';
    });
    if ([_nameError, _emailError, _passwordError, _confirmError, _termsError]
        .any((e) => e != null)) {
      return;
    }

    setState(() => _submitting = true);
    // Levantada ANTES: o redirect dispara junto com a mudança de estado de
    // autenticação, dentro do próprio `register()`.
    ref.read(precisaOnboardingProvider.notifier).state = true;
    final error = await ref.read(authControllerProvider.notifier).register(
          _name.text.trim(),
          _email.text.trim(),
          _password.text,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      ref.read(precisaOnboardingProvider.notifier).state = false;
      AppFeedback.showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const AppIcon(AppIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 8, 26, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Criar conta', style: AppTypography.h1.copyWith(fontSize: 26)),
              const SizedBox(height: AppSpacing.xs),
              Text('Você gerencia. Seu filho aprende a poupar.',
                  style: AppTypography.bodySm.copyWith(color: AppColors.ink500)),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                label: 'Nome completo',
                controller: _name,
                hint: 'Seu nome',
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                errorText: _nameError,
                onChanged: (_) => _clear(() => _nameError = null, _nameError),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'E-mail',
                controller: _email,
                hint: 'voce@email.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                errorText: _emailError,
                onChanged: (_) => _clear(() => _emailError = null, _emailError),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Senha',
                controller: _password,
                obscureText: true,
                textInputAction: TextInputAction.next,
                errorText: _passwordError,
                onChanged: (_) =>
                    _clear(() => _passwordError = null, _passwordError),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Confirmar senha',
                controller: _confirm,
                obscureText: true,
                textInputAction: TextInputAction.done,
                errorText: _confirmError,
                onSubmitted: (_) => _submit(),
                onChanged: (_) =>
                    _clear(() => _confirmError = null, _confirmError),
              ),
              const SizedBox(height: AppSpacing.lg),
              _TermsCheck(
                checked: _accepted,
                error: _termsError,
                onChanged: (v) => setState(() {
                  _accepted = v;
                  if (v) _termsError = null;
                }),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Criar conta',
                loading: _submitting,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: GestureDetector(
                  onTap: () => context.pop(),
                  behavior: HitTestBehavior.opaque,
                  child: Text.rich(
                    TextSpan(
                      text: 'Já tem conta? ',
                      style: AppTypography.bodySm
                          .copyWith(color: AppColors.ink500),
                      children: [
                        TextSpan(
                          text: 'Entrar',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.blue,
                            fontWeight: AppTypography.extraBold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _clear(VoidCallback set, String? current) {
    if (current != null) setState(set);
  }
}

class _TermsCheck extends StatelessWidget {
  const _TermsCheck({
    required this.checked,
    required this.onChanged,
    this.error,
  });

  final bool checked;
  final ValueChanged<bool> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => onChanged(!checked),
          behavior: HitTestBehavior.opaque,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: checked ? AppColors.blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: checked ? AppColors.blue : AppColors.ink400,
                    width: 1.6,
                  ),
                ),
                child: checked
                    ? const AppIcon(AppIcons.check, size: 14, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Li e aceito os ',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.ink500),
                    children: [
                      TextSpan(
                        text: 'Termos de uso',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.blue,
                          fontWeight: AppTypography.extraBold,
                        ),
                      ),
                      const TextSpan(text: ' e a '),
                      TextSpan(
                        text: 'Política de privacidade',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.blue,
                          fontWeight: AppTypography.extraBold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(error!,
              style: AppTypography.bodySm
                  .copyWith(fontSize: 12, color: AppColors.red)),
        ],
      ],
    );
  }
}
