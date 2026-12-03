import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/pix_key.dart';
import '../providers/pix_providers.dart';

/// Cadastro da chave PIX do responsável.
///
/// A chave só é usada para montar um QR estático de recebimento no cofrinho.
/// O dinheiro vai direto de quem paga para a conta do responsável: o app não
/// movimenta valor e, por isso, não existe confirmação automática — o aviso
/// disso fica visível na tela para não gerar expectativa errada.
class PixKeyScreen extends ConsumerStatefulWidget {
  const PixKeyScreen({super.key});

  @override
  ConsumerState<PixKeyScreen> createState() => _PixKeyScreenState();
}

class _PixKeyScreenState extends ConsumerState<PixKeyScreen> {
  final _keyController = TextEditingController();
  final _cityController = TextEditingController();
  PixKeyType _type = PixKeyType.cpf;
  bool _saving = false;
  bool _prefilled = false;
  // AppTextField não é FormField: o erro é exibido por `errorText`, então a
  // validação fica aqui em vez de num Form.
  String? _keyError;
  String? _cityError;

  @override
  void dispose() {
    _keyController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _prefill(PixKey current) {
    if (_prefilled || !current.registered) return;
    _prefilled = true;
    _type = current.type ?? PixKeyType.cpf;
    _keyController.text = current.key ?? '';
    _cityController.text = current.city ?? '';
  }

  /// Só confere preenchimento. O formato da chave é validado no back-end,
  /// que é quem também normaliza — duplicar a regra aqui criaria duas
  /// verdades sobre o que é uma chave válida.
  bool _validar() {
    setState(() {
      _keyError = _keyController.text.trim().isEmpty ? 'Informe a chave' : null;
      _cityError = _cityController.text.trim().isEmpty ? 'Informe a cidade' : null;
    });
    return _keyError == null && _cityError == null;
  }

  Future<void> _save() async {
    if (!_validar()) return;
    setState(() => _saving = true);
    final error = await ref.read(pixKeyProvider.notifier).save(
          type: _type,
          key: _keyController.text.trim(),
          city: _cityController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      AppFeedback.showError(context, error);
    } else {
      AppFeedback.showSuccess(context, 'Chave PIX salva');
      context.pop();
    }
  }

  Future<void> _remove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover chave PIX?'),
        content: const Text(
            'O cofrinho deixará de oferecer o QR de recebimento.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Remover')),
        ],
      ),
    );
    if (confirmed != true) return;
    final error = await ref.read(pixKeyProvider.notifier).remove();
    if (!mounted) return;
    if (error != null) {
      AppFeedback.showError(context, error);
    } else {
      _keyController.clear();
      _cityController.clear();
      AppFeedback.showSuccess(context, 'Chave removida');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pixKeyProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const AppIcon(AppIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Chave PIX'),
      ),
      body: SafeArea(
        top: false,
        child: state.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.read(pixKeyProvider.notifier).refresh(),
          ),
          data: (current) {
            _prefill(current);
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppIcon(AppIcons.info,
                          size: 20, color: AppColors.blue),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'O cofrinho mostra um QR com esta chave para alguém '
                          'presentear a criança. O dinheiro cai direto na sua '
                          'conta — depois, registre o depósito no app para o '
                          'saldo da criança aumentar.',
                          style: AppTypography.bodySm.copyWith(
                              color: AppColors.ink500, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      Text('Tipo da chave',
                          style: AppTypography.bodySm.copyWith(
                              fontWeight: AppTypography.bold)),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final t in PixKeyType.values)
                            ChoiceChip(
                              label: Text(t.label),
                              selected: _type == t,
                              onSelected: (_) => setState(() {
                                _type = t;
                                _keyError = null;
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        controller: _keyController,
                        label: 'Chave',
                        hint: _type.hint,
                        errorText: _keyError,
                        keyboardType: switch (_type) {
                          PixKeyType.email => TextInputType.emailAddress,
                          PixKeyType.phone => TextInputType.phone,
                          PixKeyType.cpf ||
                          PixKeyType.cnpj =>
                            TextInputType.number,
                          PixKeyType.random => TextInputType.text,
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _cityController,
                        label: 'Cidade',
                        hint: 'Belo Horizonte',
                        errorText: _cityError,
                        textCapitalization: TextCapitalization.words,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: current.registered ? 'Salvar alterações' : 'Cadastrar chave',
                  onPressed: _saving ? null : _save,
                  loading: _saving,
                ),
                if (current.registered) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextButton(
                    onPressed: _remove,
                    child: const Text('Remover chave',
                        style: TextStyle(color: AppColors.red)),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
