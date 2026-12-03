import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';

/// Notification preferences. Toggles are kept in local state for now; wire to
/// a settings endpoint when the contract is available.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _values = <String, bool>{
    'taskApproval': true,
    'goalReached': true,
    'movements': true,
    'deviceOffline': true,
    'weeklySummary': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const AppIcon(AppIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Notificações'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            _label('Atividade das crianças'),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: 4),
              child: Column(
                children: [
                  _tile('taskApproval', 'Tarefa aguardando aprovação',
                      'Quando a criança marca no cofrinho'),
                  const Divider(height: 1),
                  _tile('goalReached', 'Meta atingida 🎉',
                      'Quando uma meta chega a 100%'),
                  const Divider(height: 1),
                  _tile('movements', 'Depósitos e gastos',
                      'Movimentações no saldo'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _label('Dispositivo e resumos'),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: 4),
              child: Column(
                children: [
                  _tile('deviceOffline', 'Cofrinho offline',
                      'Se um dispositivo perde conexão'),
                  const Divider(height: 1),
                  _tile('weeklySummary', 'Resumo semanal',
                      'Todo domingo, 20h'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text.toUpperCase(),
      style: AppTypography.caption.copyWith(color: AppColors.ink400));

  Widget _tile(String key, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTypography.bodySm
                        .copyWith(fontWeight: AppTypography.bold)),
                Text(subtitle,
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.ink500, fontSize: 12)),
              ],
            ),
          ),
          Switch.adaptive(
            value: _values[key]!,
            activeTrackColor: AppColors.blue,
            onChanged: (v) => setState(() => _values[key] = v),
          ),
        ],
      ),
    );
  }
}
