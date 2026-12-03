import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../devices/domain/usecases/devices_usecases.dart';
import '../../../devices/presentation/providers/devices_providers.dart';
import '../../../devices/presentation/widgets/pairing_code_field.dart';
import '../providers/onboarding_controller.dart';
import '../widgets/onboarding_scaffold.dart';

/// Passo 4 — conectar o cofrinho.
///
/// Quem exibe o código é o dispositivo; aqui o adulto só digita. Pulável
/// porque o cofrinho pode nem estar por perto na hora do cadastro — e porque
/// a mesma tela existe avulsa, em Mais → Dispositivos pareados.
class OnboardingDeviceStep extends ConsumerStatefulWidget {
  const OnboardingDeviceStep({
    super.key,
    required this.childId,
    required this.childName,
    required this.onVoltar,
    required this.onPular,
  });

  final String childId;
  final String childName;
  final VoidCallback onVoltar;
  final VoidCallback onPular;

  @override
  ConsumerState<OnboardingDeviceStep> createState() =>
      _OnboardingDeviceStepState();
}

class _OnboardingDeviceStepState extends ConsumerState<OnboardingDeviceStep> {
  final _codigo = TextEditingController();
  final _foco = FocusNode();
  bool _enviando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    // A caixa "da vez" ganha um anel azul; sem ouvir o foco, o anel ficaria
    // desenhado depois que o teclado já fechou.
    _foco.addListener(_repintar);
  }

  void _repintar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _foco.removeListener(_repintar);
    _codigo.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _aoDigitar(String valor) {
    setState(() => _erro = null);
    if (valor.length == PairingCodeField.length) _enviar();
  }

  Future<void> _enviar() async {
    if (_enviando || _codigo.text.length != PairingCodeField.length) return;
    setState(() {
      _enviando = true;
      _erro = null;
    });
    _foco.unfocus();

    final resultado = await sl<ClaimPairing>()(
      ClaimPairingParams(childId: widget.childId, code: _codigo.text),
    );
    if (!mounted) return;

    resultado.fold(
      (falha) {
        setState(() {
          _enviando = false;
          _erro = falha.message;
        });
        _codigo.selection = TextSelection(
            baseOffset: 0, extentOffset: _codigo.text.length);
        // Depois do frame: pedir foco no meio do setState chega cedo demais,
        // antes de o campo voltar a aceitar entrada.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _foco.requestFocus();
        });
      },
      (_) {
        ref.read(devicesProvider.notifier).refresh();
        ref.read(onboardingControllerProvider.notifier).dispositivoVinculado();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      step: OnboardingStep.dispositivo,
      titulo: 'Conectar o cofrinho',
      subtitulo:
          'Ligue o cofrinho de ${widget.childName}. Sem criança vinculada, ele '
          'mostra seis números na telinha.',
      onVoltar: widget.onVoltar,
      onPular: widget.onPular,
      rodape: [
        AppButton(
          label: 'Conectar',
          loading: _enviando,
          onPressed: _codigo.text.length == PairingCodeField.length && !_enviando
              ? _enviar
              : null,
        ),
        AppButton.text(
          label: 'Não tenho o cofrinho agora',
          onPressed: widget.onPular,
          expand: true,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PairingCodeField(
            controller: _codigo,
            focus: _foco,
            onChanged: _aoDigitar,
            onSubmitted: (_) => _enviar(),
            hasError: _erro != null,
            enabled: !_enviando,
          ),
          if (_erro != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppIcon(AppIcons.info, size: 18, color: AppColors.red),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(_erro!,
                      style: AppTypography.bodySm
                          .copyWith(color: AppColors.red, fontSize: 13)),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            'O código vale 10 minutos e só pode ser usado uma vez. Se expirar, '
            'o cofrinho mostra outro sozinho.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm
                .copyWith(color: AppColors.ink400, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
