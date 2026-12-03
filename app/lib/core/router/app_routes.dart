/// Centralized route paths and names for go_router.
abstract final class AppRoutes {
  // Auth (outside the shell)
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const forgotPasswordSent = '/forgot-password/sent';
  static const changePassword = '/change-password';

  // Onboarding (autenticado, mas fora do shell: não tem abas nem voltar)
  static const onboarding = '/onboarding';

  // Shell tabs
  static const home = '/home';
  static const tasks = '/tasks';
  static const goals = '/goals';
  static const transactions = '/transactions';
  static const more = '/more';

  // Children (pushed over the shell)
  static const childDetail = 'child'; // /home/child/:id
  static const childForm = 'child-form'; // add/edit

  // Named routes for pushes
  static const nChildDetail = 'childDetail';
  static const nChildForm = 'childForm';
  static const nTaskForm = 'taskForm';
  static const nGoalForm = 'goalForm';
  static const nDeposit = 'deposit';
  static const nExpense = 'expense';
  static const nRedeemGoal = 'redeemGoal';
  static const nDevices = 'devices';
  static const nPairDevice = 'pairDevice';
  static const nConfigureDevice = 'configureDevice';
  static const nQuiz = 'quiz';
  static const nProfile = 'profile';
  static const nNotifications = 'notifications';
  static const nChangePassword = 'changePassword';
  static const nPixKey = 'pixKey';
}
