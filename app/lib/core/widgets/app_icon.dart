import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

/// Names of the SVG icons bundled under `assets/icons/`.
abstract final class AppIcons {
  static const alert = 'alert';
  static const arrowDown = 'arrow-down';
  static const arrowUp = 'arrow-up';
  static const award = 'award';
  static const battery = 'battery';
  static const bell = 'bell';
  static const brightness = 'brightness';
  static const calendar = 'calendar';
  static const cart = 'cart';
  static const check = 'check';
  static const chevronDown = 'chevron-down';
  static const chevronLeft = 'chevron-left';
  static const chevronRight = 'chevron-right';
  static const clock = 'clock';
  static const close = 'close';
  static const edit = 'edit';
  static const eye = 'eye';
  static const help = 'help';
  static const info = 'info';
  static const lock = 'lock';
  static const logout = 'logout';
  static const mail = 'mail';
  static const minus = 'minus';
  static const navExtrato = 'nav-extrato';
  static const navInicio = 'nav-inicio';
  static const navMais = 'nav-mais';
  static const navMetas = 'nav-metas';
  static const navTarefas = 'nav-tarefas';
  static const piggy = 'piggy';
  static const plus = 'plus';
  static const qrCode = 'qr-code';
  static const quizShield = 'quiz-shield';
  static const refresh = 'refresh';
  static const trash = 'trash';
  static const userPlus = 'user-plus';
  static const user = 'user';
  static const volume = 'volume';
  static const wallet = 'wallet';
  static const wifi = 'wifi';
}

/// Renders an SVG icon from `assets/icons/<name>.svg`, tinted to [color].
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.name, {
    super.key,
    this.size = 22,
    this.color = AppColors.ink900,
  });

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
