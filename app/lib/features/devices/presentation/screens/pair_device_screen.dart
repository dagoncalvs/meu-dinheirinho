import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../domain/entities/device.dart';
import '../../domain/usecases/devices_usecases.dart';
import '../providers/devices_providers.dart';
import '../widgets/pairing_code_field.dart';

/// Tela 15 — parear cofrinho.
///
/// O sentido do fluxo é o contrário do que esta tela fazia antes: quem exibe o
/// código é o COFRINHO, e o responsável digita aqui. A versão anterior gerava
/// um QR e pedia "aponte a câmera do cofrinho para este código" — o cofrinho
/// não tem câmera, então aquele pareamento nunca podia concluir.
///
/// O código de 6 dígitos vale 10 minutos e serve uma vez. Ele não é credencial:
/// quem busca o token é o próprio cofrinho, com um segredo que só ele conhece.
class PairDeviceScreen extends ConsumerStatefulWidget {
  const PairDeviceScreen({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<PairDeviceScreen> createState() => _PairDeviceScreenState();
}

class _PairDeviceScreenState extends ConsumerState<PairDeviceScreen> {
  // Um campo só, invisível, por trás das seis caixas. Seis campos de verdade
  // exigiriam pular o foco a cada tecla — e quebrariam no apagar e no colar.
  final _controller = TextEditingController();
  final _focus = FocusNode();

  bool _enviando = false;
  String? _erro;
  PairingClaim? _ok;

  @override
  void initState() {
    super.initState();
    // A caixa "da vez" ganha um anel azul; sem ouvir o foco, o anel ficaria
    // desenhado depois que o teclado já fechou.
    _focus.addListener(_repintar);
  }

  void _repintar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focus.removeListener(_repintar);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _codigo => _controller.text;

  void _aoDigitar(String valor) {
    // Digitar depois de um erro limpa o erro: deixá-lo na tela enquanto o
    // usuário corrige faz parecer que a correção também falhou.
    setState(() => _erro = null);
    // Seis dígitos é o código inteiro — não há o que esperar de um botão.
    if (valor.length == 6) _enviar();
  }

  Future<void> _enviar() async {
    if (_enviando || _codigo.length != 6) return;
    setState(() {
      _enviando = true;
      _erro = null;
    });
    _focus.unfocus();

    final result = await sl<ClaimPairing>()(
      ClaimPairingParams(childId: widget.childId, code: _codigo),
    );
    if (!mounted) return;

    result.fold(
      (f) {
        setState(() {
          _enviando = false;
          _erro = f.message;
        });
        // O que foi digitado FICA, selecionado. Limpar o campo obrigaria a
        // redigitar os seis números por causa de um errinho num só — e deixaria
        // o botão "Parear" sem função nenhuma, já que seis dígitos novos
        // disparam o envio sozinhos.
        _controller.selection =
            TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
        // Depois do frame: pedir foco no meio do setState chega cedo demais,
        // antes de o campo voltar a aceitar entrada.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focus.requestFocus();
        });
      },
      (claim) {
        // O cofrinho só descobre daqui a até 3 segundos, na próxima consulta
        // dele. A lista de dispositivos é atualizada mesmo assim: o vínculo já
        // existe, e o device aparece assim que buscar o token.
        ref.read(devicesProvider.notifier).refresh();
        setState(() {
          _enviando = false;
          _ok = claim;
        });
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
        title: const Text('Parear cofrinho'),
      ),
      body: SafeArea(
        top: false,
        child: _ok != null ? _Sucesso(claim: _ok!) : _formulario(),
      ),
    );
  }

  Widget _formulario() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ligue o cofrinho. Quando ele não está vinculado a nenhuma criança, '
            'mostra seis números na telinha. Digite-os aqui.',
            style: AppTypography.bodySm.copyWith(color: AppColors.ink500),
          ),
          const SizedBox(height: AppSpacing.xl),
          PairingCodeField(
            controller: _controller,
            focus: _focus,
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
                  child: Text(
                    _erro!,
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.red, fontSize: 13),
                  ),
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
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Parear',
            loading: _enviando,
            onPressed: _codigo.length == 6 && !_enviando ? _enviar : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          const _Passo(
            numero: 1,
            texto: 'Ligue o cofrinho e espere ele achar o Wi-Fi.',
          ),
          const _Passo(
            numero: 2,
            texto: 'Leia os seis números abaixo de "CÓDIGO DO COFRINHO".',
          ),
          const _Passo(
            numero: 3,
            texto: 'Digite aqui. O cofrinho se conecta em poucos segundos.',
          ),
        ],
      ),
    );
  }
}

class _Sucesso extends StatelessWidget {
  const _Sucesso({required this.claim});

  final PairingClaim claim;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  size: 46, color: Colors.white),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Cofrinho de ${claim.childName}',
            textAlign: TextAlign.center,
            style: AppTypography.h1.copyWith(fontSize: 24),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'O cofrinho vai mostrar o nome em poucos segundos. '
            'Se ainda estiver no código, espere a próxima verificação.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.ink500),
          ),
          const Spacer(),
          AppButton(label: 'Concluir', onPressed: () => context.pop()),
        ],
      ),
    );
  }
}

class _Passo extends StatelessWidget {
  const _Passo({required this.numero, required this.texto});
  final int numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.blue,
              shape: BoxShape.circle,
            ),
            child: Text('$numero',
                style: AppTypography.caption
                    .copyWith(color: Colors.white, letterSpacing: 0)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(texto, style: AppTypography.bodySm),
            ),
          ),
        ],
      ),
    );
  }
}
