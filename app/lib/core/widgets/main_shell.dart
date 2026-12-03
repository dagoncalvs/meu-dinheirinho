import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_icon.dart';

/// Bottom-navigation scaffold wrapping the 5 main tabs. Uses go_router's
/// [StatefulNavigationShell] so each tab preserves its own navigation state.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _tabs = <_TabSpec>[
    _TabSpec(icon: AppIcons.navInicio, label: 'Início'),
    _TabSpec(icon: AppIcons.navTarefas, label: 'Tarefas'),
    _TabSpec(icon: AppIcons.navMetas, label: 'Metas'),
    _TabSpec(icon: AppIcons.navExtrato, label: 'Extrato'),
    _TabSpec(icon: AppIcons.navMais, label: 'Mais'),
  ];

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      // Tapping the active tab returns it to its root.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = navigationShell.currentIndex;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: _NavItem(
                      spec: _tabs[i],
                      active: i == current,
                      onTap: () => _onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec({required this.icon, required this.label});
  final String icon;
  final String label;
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.spec,
    required this.active,
    required this.onTap,
  });

  final _TabSpec spec;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.blue : AppColors.ink400;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIcon(spec.icon, size: 24, color: color),
          const SizedBox(height: 4),
          Text(
            spec.label,
            style: AppTypography.caption.copyWith(
              fontSize: 10,
              letterSpacing: 0,
              color: color,
              fontWeight:
                  active ? AppTypography.extraBold : AppTypography.bold,
            ),
          ),
        ],
      ),
    );
  }
}
