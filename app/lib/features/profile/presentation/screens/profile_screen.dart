import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/settings_tile.dart';
import '../../../auth/presentation/providers/auth_controller.dart';

/// The "Mais" tab: responsible profile + settings hub.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await AppFeedback.confirmDestructive(
      context,
      title: 'Sair da conta?',
      message: 'Você precisará entrar novamente para gerenciar as crianças.',
      confirmLabel: 'Sair',
      icon: AppIcons.logout,
    );
    if (!ok) return;
    await ref.read(authControllerProvider.notifier).logout();
    // The router guard redirects to /login on unauthenticated state.
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
          children: [
            Text('Perfil', style: AppTypography.h1.copyWith(fontSize: 26)),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Row(
                children: [
                  AppAvatar(
                    name: user?.displayName ?? 'M',
                    size: 60,
                    radius: 18,
                    gradient: kBrandGradientProfile,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.displayName ?? 'Responsável',
                            style: AppTypography.h3.copyWith(fontSize: 17),
                            overflow: TextOverflow.ellipsis),
                        Text(user?.email ?? '',
                            style: AppTypography.bodySm.copyWith(
                                color: AppColors.ink500, fontSize: 13),
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel('Conta'),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  SettingsTile(
                    icon: AppIcons.award,
                    iconColor: AppColors.amberDark,
                    iconBackground: AppColors.amberTint,
                    title: 'Educação financeira',
                    subtitle: 'Perguntas e recompensas do quiz',
                    onTap: () => context.pushNamed(AppRoutes.nQuiz),
                  ),
                  const Divider(indent: 64, height: 1),
                  SettingsTile(
                    icon: AppIcons.piggy,
                    iconColor: AppColors.teal,
                    iconBackground: AppColors.tealTint,
                    title: 'Dispositivos pareados',
                    subtitle: 'Cofrinhos das crianças',
                    onTap: () => context.pushNamed(AppRoutes.nDevices),
                  ),
                  const Divider(indent: 64, height: 1),
                  SettingsTile(
                    icon: AppIcons.qrCode,
                    iconColor: AppColors.blue,
                    iconBackground: AppColors.blueTint,
                    title: 'Chave PIX',
                    subtitle: 'QR de recebimento no cofrinho',
                    onTap: () => context.pushNamed(AppRoutes.nPixKey),
                  ),
                  const Divider(indent: 64, height: 1),
                  SettingsTile(
                    icon: AppIcons.lock,
                    title: 'Alterar senha',
                    onTap: () => context.pushNamed(AppRoutes.nChangePassword),
                  ),
                  const Divider(indent: 64, height: 1),
                  SettingsTile(
                    icon: AppIcons.bell,
                    title: 'Notificações',
                    onTap: () => context.pushNamed(AppRoutes.nNotifications),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel('Sobre'),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  SettingsTile(
                    icon: AppIcons.info,
                    title: 'Sobre o app',
                    trailing: Text('v1.0',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.ink500)),
                  ),
                  const Divider(indent: 64, height: 1),
                  SettingsTile(
                    icon: AppIcons.help,
                    title: 'Ajuda e suporte',
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              borderColor: AppColors.redTint,
              onTap: () => _logout(context, ref),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AppIcon(AppIcons.logout, size: 20, color: AppColors.red),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Sair da conta',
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

const kBrandGradientProfile = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.blue, AppColors.teal],
);

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text.toUpperCase(),
        style: AppTypography.caption.copyWith(color: AppColors.ink400));
  }
}
