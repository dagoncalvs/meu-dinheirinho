import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../providers/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _submitting = false;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _emailError = Validators.email(_email.text);
      _passwordError = Validators.required(_password.text, field: 'A senha');
    });
    if (_emailError != null || _passwordError != null) return;

    setState(() => _submitting = true);
    final error = await ref
        .read(authControllerProvider.notifier)
        .login(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      AppFeedback.showError(context, error);
    }
    // On success the router guard redirects to /home automatically.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(26, 28, 26, 30),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 58),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 28),
                    const BrandLogo(),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Meu Dinheirinho',
                        style: AppTypography.h1.copyWith(fontSize: 24)),
                    const SizedBox(height: AppSpacing.xs),
                    Text('Bem-vindo de volta 👋',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.ink500)),
                    const SizedBox(height: 36),
                    AppTextField(
                      label: 'E-mail',
                      controller: _email,
                      hint: 'voce@email.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      errorText: _emailError,
                      leading: const AppIcon(AppIcons.mail,
                          size: 18, color: AppColors.ink400),
                      onChanged: (_) {
                        if (_emailError != null) {
                          setState(() => _emailError = null);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: 'Senha',
                      controller: _password,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      errorText: _passwordError,
                      onSubmitted: (_) => _submit(),
                      leading: const AppIcon(AppIcons.lock,
                          size: 18, color: AppColors.ink400),
                      trailing: GestureDetector(
                        onTap: () => setState(() => _obscure = !_obscure),
                        child: AppIcon(AppIcons.eye,
                            size: 20, color: AppColors.ink400),
                      ),
                      onChanged: (_) {
                        if (_passwordError != null) {
                          setState(() => _passwordError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 36),
                    AppButton(
                      label: 'Entrar',
                      loading: _submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _FooterLink(
                      leading: 'Não tem conta? ',
                      action: 'Criar conta',
                      onTap: () => context.push(AppRoutes.register),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({
    required this.leading,
    required this.action,
    required this.onTap,
  });

  final String leading;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Text.rich(
        TextSpan(
          text: leading,
          style: AppTypography.bodySm.copyWith(color: AppColors.ink500),
          children: [
            TextSpan(
              text: action,
              style: AppTypography.bodySm.copyWith(
                color: AppColors.blue,
                fontWeight: AppTypography.extraBold,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
