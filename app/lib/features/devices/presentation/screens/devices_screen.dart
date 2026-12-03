import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/dashed_add_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/soft_icon_tile.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../domain/entities/device.dart';
import '../providers/devices_providers.dart';

class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  Future<void> _pair(BuildContext context, WidgetRef ref) async {
    final children = ref.read(childrenListProvider).valueOrNull ?? const [];
    if (children.isEmpty) {
      AppFeedback.showError(context, 'Cadastre uma criança antes de parear.');
      return;
    }
    // If more than one child, ask which; otherwise pair the only one.
    String childId = children.first.id;
    if (children.length > 1) {
      final chosen = await showModalBottomSheet<String>(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text('Parear para qual criança?',
                    style: AppTypography.h3),
              ),
              for (final c in children)
                ListTile(
                  title: Text(c.name),
                  onTap: () => Navigator.of(context).pop(c.id),
                ),
            ],
          ),
        ),
      );
      if (chosen == null) return;
      childId = chosen;
    }
    if (!context.mounted) return;
    context.pushNamed(AppRoutes.nPairDevice, queryParameters: {'childId': childId});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(devicesProvider);
    final children = ref.watch(childrenListProvider).valueOrNull ?? const [];
    String childName(String id) =>
        children.where((c) => c.id == id).firstOrNull?.name ?? 'Criança';

    return Scaffold(
      appBar: AppBar(
        title: Text('Dispositivos', style: AppTypography.h1.copyWith(fontSize: 26)),
      ),
      body: SafeArea(
        top: false,
        child: devicesAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.read(devicesProvider.notifier).refresh(),
          ),
          data: (devices) {
            if (devices.isEmpty) {
              return RefreshIndicator(
                color: AppColors.blue,
                onRefresh: () => ref.read(devicesProvider.notifier).refresh(),
                child: ListView(children: [
                  const SizedBox(height: 24),
                  EmptyState(
                    iconBackground: AppColors.tealTint,
                    icon: const AppIcon(AppIcons.piggy, size: 34, color: AppColors.teal),
                    title: 'Nenhum cofrinho pareado',
                    message:
                        'Conecte um cofrinho digital para enviar tarefas, quizzes e a comemoração das metas para a criança.',
                    actionLabel: '+ Parear cofrinho',
                    onAction: () => _pair(context, ref),
                  ),
                ]),
              );
            }
            return RefreshIndicator(
              color: AppColors.blue,
              onRefresh: () => ref.read(devicesProvider.notifier).refresh(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
                children: [
                  Text('Cofrinhos pareados por criança',
                      style: AppTypography.bodySm
                          .copyWith(color: AppColors.ink500)),
                  const SizedBox(height: AppSpacing.md),
                  for (final d in devices) ...[
                    _DeviceCard(
                      device: d,
                      childName: childName(d.childId),
                      onConfigure: () => context.pushNamed(
                        AppRoutes.nConfigureDevice,
                        pathParameters: {'id': d.id},
                        extra: d,
                      ),
                      onUnpair: () => _unpair(context, ref, d),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  DashedAddButton(
                    label: 'Parear novo cofrinho',
                    onTap: () => _pair(context, ref),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _InfoBanner(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _unpair(
      BuildContext context, WidgetRef ref, Device device) async {
    final ok = await AppFeedback.confirmDestructive(
      context,
      title: 'Desparear cofrinho?',
      message:
          'O acesso do cofrinho à conta será revogado. O saldo da criança é preservado no app.',
      confirmLabel: 'Desparear',
    );
    if (!ok) return;
    final result =
        await ref.read(devicesRepositoryProvider).unpairDevice(device.id);
    if (!context.mounted) return;
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.read(devicesProvider.notifier).refresh();
        AppFeedback.showSuccess(context, 'Cofrinho despareado');
      },
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({
    required this.device,
    required this.childName,
    required this.onConfigure,
    required this.onUnpair,
  });

  final Device device;
  final String childName;
  final VoidCallback onConfigure;
  final VoidCallback onUnpair;

  @override
  Widget build(BuildContext context) {
    final battery = device.batteryPercent;
    final batteryColor = battery == null
        ? AppColors.ink500
        : battery < 30
            ? AppColors.amberDark
            : AppColors.green;
    return AppCard(
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SoftIconTile(
                size: 44,
                radius: 13,
                background: AppColors.tealTint,
                child: AppIcon(AppIcons.piggy, size: 24, color: AppColors.teal),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(device.name,
                        style: AppTypography.h3.copyWith(fontSize: 16)),
                    Text(
                      [
                        if (device.deviceCode != null) 'ID ${device.deviceCode}',
                        if (device.firmwareVersion != null)
                          'v${device.firmwareVersion}',
                      ].join(' · '),
                      style: AppTypography.bodySm
                          .copyWith(color: AppColors.ink500, fontSize: 12),
                    ),
                  ],
                ),
              ),
              device.isOnline
                  ? const StatusChip.online()
                  : const StatusChip.offline(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _Stat(
                label: 'Bateria',
                value: battery == null ? '—' : '$battery%',
                color: batteryColor,
              ),
              const SizedBox(width: AppSpacing.xl),
              _Stat(
                label: 'Última sincronia',
                value: device.lastSyncAt == null
                    ? '—'
                    : Dates.relative(device.lastSyncAt!),
                color: AppColors.ink700,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                    label: 'Configurar', onPressed: onConfigure),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton.text(
                  label: 'Desparear',
                  onPressed: onUnpair,
                  expand: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTypography.bodySm
                .copyWith(color: AppColors.ink500, fontSize: 12)),
        Text(value,
            style: AppTypography.h3.copyWith(fontSize: 15, color: color)),
      ],
    );
  }
}

class _InfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.blueTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIcon(AppIcons.info, size: 20, color: AppColors.blue),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Desparear revoga o acesso do cofrinho à conta. O saldo da criança é preservado no app.',
              style: AppTypography.bodySm
                  .copyWith(color: AppColors.blueDark, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
