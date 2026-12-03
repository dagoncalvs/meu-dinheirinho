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
import '../../domain/entities/device.dart';
import '../../domain/repositories/devices_repository.dart';
import '../providers/devices_providers.dart';

class ConfigureDeviceScreen extends ConsumerStatefulWidget {
  const ConfigureDeviceScreen({super.key, required this.device});

  final Device device;

  @override
  ConsumerState<ConfigureDeviceScreen> createState() =>
      _ConfigureDeviceScreenState();
}

class _ConfigureDeviceScreenState extends ConsumerState<ConfigureDeviceScreen> {
  late final TextEditingController _name;
  late double _volume;
  late double _brightness;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.device.name);
    _volume = widget.device.volumePercent.toDouble();
    _brightness = widget.device.brightnessPercent.toDouble();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final result = await ref.read(devicesRepositoryProvider).configureDevice(
          widget.device.id,
          DeviceConfig(
            name: _name.text.trim(),
            volumePercent: _volume.round(),
            brightnessPercent: _brightness.round(),
          ),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.read(devicesProvider.notifier).refresh();
        AppFeedback.showSuccess(context, 'Configurações salvas');
        context.pop();
      },
    );
  }

  Future<void> _unpair() async {
    final ok = await AppFeedback.confirmDestructive(
      context,
      title: 'Desparear cofrinho?',
      message:
          'O acesso do cofrinho à conta será revogado. O saldo da criança é preservado no app.',
      confirmLabel: 'Desparear',
    );
    if (!ok) return;
    final result =
        await ref.read(devicesRepositoryProvider).unpairDevice(widget.device.id);
    if (!mounted) return;
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.read(devicesProvider.notifier).refresh();
        AppFeedback.showSuccess(context, 'Cofrinho despareado');
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.device;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const AppIcon(AppIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Configurar cofrinho'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.tealTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const AppIcon(AppIcons.piggy, size: 22, color: AppColors.teal),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.name,
                            style: AppTypography.bodySm
                                .copyWith(fontWeight: AppTypography.bold)),
                        Text(
                          [
                            d.isOnline ? 'Online' : 'Offline',
                            if (d.batteryPercent != null)
                              'bateria ${d.batteryPercent}%',
                            if (d.firmwareVersion != null) 'v${d.firmwareVersion}',
                          ].join(' · '),
                          style: AppTypography.bodySm.copyWith(
                              color: AppColors.tealDark, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Nome do cofrinho',
              controller: _name,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.lg),
            _SliderCard(
              label: 'Volume dos sons',
              value: _volume,
              color: AppColors.blue,
              onChanged: (v) => setState(() => _volume = v),
            ),
            const SizedBox(height: AppSpacing.md),
            _SliderCard(
              label: 'Brilho da tela',
              value: _brightness,
              color: AppColors.amber,
              onChanged: (v) => setState(() => _brightness = v),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Salvar', loading: _saving, onPressed: _save),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              borderColor: AppColors.redTint,
              onTap: _unpair,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AppIcon(AppIcons.trash, size: 20, color: AppColors.red),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Desparear cofrinho',
                      style: AppTypography.button
                          .copyWith(color: AppColors.red, fontSize: 15)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderCard extends StatelessWidget {
  const _SliderCard({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: AppTypography.bodySm
                      .copyWith(fontWeight: AppTypography.bold)),
              Text('${value.round()}%',
                  style: AppTypography.h3.copyWith(fontSize: 15, color: color)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              inactiveTrackColor: AppColors.line,
              thumbColor: color,
              trackHeight: 8,
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: value,
              max: 100,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
