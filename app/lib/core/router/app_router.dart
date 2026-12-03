import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/children/domain/entities/child.dart';
import '../../features/children/presentation/screens/child_detail_screen.dart';
import '../../features/children/presentation/screens/child_form_screen.dart';
import '../../features/children/presentation/screens/dashboard_screen.dart';
import '../../features/devices/domain/entities/device.dart';
import '../../features/devices/presentation/screens/configure_device_screen.dart';
import '../../features/devices/presentation/screens/devices_screen.dart';
import '../../features/devices/presentation/screens/pair_device_screen.dart';
import '../../features/goals/domain/entities/goal.dart';
import '../../features/goals/presentation/screens/goal_form_screen.dart';
import '../../features/goals/presentation/screens/goals_screen.dart';
import '../../features/onboarding/presentation/providers/onboarding_controller.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/goals/presentation/screens/redeem_goal_screen.dart';
import '../../features/pix/presentation/screens/pix_key_screen.dart';
import '../../features/profile/presentation/screens/change_password_screen.dart';
import '../../features/profile/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/quiz/presentation/screens/quiz_screen.dart';
import '../../features/tasks/domain/entities/task.dart';
import '../../features/tasks/presentation/screens/task_form_screen.dart';
import '../../features/tasks/presentation/screens/tasks_screen.dart';
import '../../features/transactions/presentation/screens/extrato_screen.dart';
import '../../features/transactions/presentation/screens/money_movement_screen.dart';
import '../widgets/main_shell.dart';
import 'app_routes.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _homeKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _tasksKey = GlobalKey<NavigatorState>(debugLabel: 'tasks');
final _goalsKey = GlobalKey<NavigatorState>(debugLabel: 'goals');
final _txKey = GlobalKey<NavigatorState>(debugLabel: 'transactions');
final _moreKey = GlobalKey<NavigatorState>(debugLabel: 'more');

/// Builds the app router, wiring the redirect guard to [authControllerProvider].
final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefreshNotifier(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;

      const authRoutes = {
        AppRoutes.login,
        AppRoutes.register,
      };
      final onSplash = loc == AppRoutes.splash;
      final onAuthRoute = authRoutes.contains(loc);

      switch (auth.status) {
        case AuthStatus.unknown:
          return onSplash ? null : AppRoutes.splash;
        case AuthStatus.unauthenticated:
          return onAuthRoute ? null : AppRoutes.login;
        case AuthStatus.authenticated:
          // Conta recém-criada vai para o onboarding, não para o dashboard
          // vazio. A bandeira é baixada pela própria tela ao sair.
          if (ref.read(precisaOnboardingProvider) &&
              loc != AppRoutes.onboarding) {
            return AppRoutes.onboarding;
          }
          if (onSplash || onAuthRoute) return AppRoutes.home;
          return null;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _tasksKey,
            routes: [
              GoRoute(
                path: AppRoutes.tasks,
                builder: (context, state) => const TasksScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _goalsKey,
            routes: [
              GoRoute(
                path: AppRoutes.goals,
                builder: (context, state) => const GoalsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _txKey,
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                builder: (context, state) => const ExtratoScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _moreKey,
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // ---- Routes pushed over the shell (cover the bottom nav) ----
      GoRoute(
        path: '/child/:id',
        name: AppRoutes.nChildDetail,
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            ChildDetailScreen(childId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/child-form',
        name: AppRoutes.nChildForm,
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            ChildFormScreen(child: state.extra as Child?),
      ),
      // Placeholders replaced in M5/M6.
      GoRoute(
        path: '/deposit/:id',
        name: AppRoutes.nDeposit,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => MoneyMovementScreen(
          mode: MovementMode.deposit,
          child: state.extra as Child,
        ),
      ),
      GoRoute(
        path: '/expense/:id',
        name: AppRoutes.nExpense,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => MoneyMovementScreen(
          mode: MovementMode.expense,
          child: state.extra as Child,
        ),
      ),
      GoRoute(
        path: '/task-form',
        name: AppRoutes.nTaskForm,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => TaskFormScreen(
          task: state.extra as Task?,
          initialChildId: state.uri.queryParameters['childId'],
        ),
      ),
      GoRoute(
        path: '/goal-form',
        name: AppRoutes.nGoalForm,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => GoalFormScreen(
          goal: state.extra as Goal?,
          initialChildId: state.uri.queryParameters['childId'],
        ),
      ),
      GoRoute(
        path: '/redeem-goal/:id',
        name: AppRoutes.nRedeemGoal,
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            RedeemGoalScreen(goal: state.extra as Goal),
      ),

      // Profile / settings
      GoRoute(
        path: '/change-password',
        name: AppRoutes.nChangePassword,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/pix-key',
        name: AppRoutes.nPixKey,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const PixKeyScreen(),
      ),
      GoRoute(
        path: '/notifications',
        name: AppRoutes.nNotifications,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Quiz
      GoRoute(
        path: '/quiz',
        name: AppRoutes.nQuiz,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const QuizScreen(),
      ),

      // Devices
      GoRoute(
        path: '/devices',
        name: AppRoutes.nDevices,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const DevicesScreen(),
      ),
      GoRoute(
        path: '/pair-device',
        name: AppRoutes.nPairDevice,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => PairDeviceScreen(
          childId: state.uri.queryParameters['childId']!,
        ),
      ),
      GoRoute(
        path: '/configure-device/:id',
        name: AppRoutes.nConfigureDevice,
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            ConfigureDeviceScreen(device: state.extra as Device),
      ),
    ],
  );
});

/// Bridges Riverpod auth-state changes to go_router's [refreshListenable].
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(this._ref) {
    _sub = _ref.listen<AuthState>(
      authControllerProvider,
      (_, _) => notifyListeners(),
    );
  }

  final Ref _ref;
  late final ProviderSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}
