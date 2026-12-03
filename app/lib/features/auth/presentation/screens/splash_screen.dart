import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';

/// Opening screen shown while the session is being resolved. The router
/// redirects away from here once auth state is known.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2E6BF3), Color(0xFF1D4ED8), Color(0xFF0FA3A6)],
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 112,
                height: 112,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                ),
                child: const AppIcon(AppIcons.piggy, size: 60, color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Meu Dinheirinho',
                  style: AppTypography.h1.copyWith(color: Colors.white, fontSize: 30)),
              const SizedBox(height: AppSpacing.sm),
              Text('A mesada que ensina a poupar',
                  style: AppTypography.bodySm
                      .copyWith(color: Colors.white.withValues(alpha: 0.85))),
              const Spacer(),
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.6),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('versão 1.0',
                  style: AppTypography.bodySm
                      .copyWith(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
