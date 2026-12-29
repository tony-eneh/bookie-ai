import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bookie_ai/core/analytics/analytics.dart';
import 'package:bookie_ai/core/motion/motion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookie_ai/features/splash/splash_screen.dart';
import 'package:bookie_ai/features/onboarding/onboarding_screen.dart';
import 'package:bookie_ai/features/auth/login_screen.dart';
import 'package:bookie_ai/features/auth/register_screen.dart';
import 'package:bookie_ai/features/auth/forgot_password_screen.dart';
import 'package:bookie_ai/features/home/dashboard_screen.dart';
import 'package:bookie_ai/features/accounts/accounts_screen.dart';
import 'package:bookie_ai/features/accounts/account_detail_screen.dart';
import 'package:bookie_ai/features/transactions/transactions_screen.dart';
import 'package:bookie_ai/features/transactions/transaction_detail_screen.dart';
import 'package:bookie_ai/features/assistant/assistant_screen.dart';
import 'package:bookie_ai/features/budgets/budgets_screen.dart';
import 'package:bookie_ai/features/goals/goals_screen.dart';
import 'package:bookie_ai/features/goals/goal_detail_screen.dart';
import 'package:bookie_ai/features/settings/settings_screen.dart';
import 'package:bookie_ai/features/clarifications/clarifications_screen.dart';
import 'package:bookie_ai/features/insights/insights_screen.dart';
import 'package:bookie_ai/features/notifications/notifications_screen.dart';
import 'package:bookie_ai/data/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever the auth status changes (e.g. session expiry).
  final authStatus = ValueNotifier(ref.read(authProvider).status);
  ref.listen(authProvider, (_, next) => authStatus.value = next.status);
  ref.onDispose(authStatus.dispose);
  final router = AppRouter.create(authStatus);
  // Screen views by route pattern (/accounts/:id), never ids.
  void onRoute() =>
      Analytics.screen(router.routerDelegate.currentConfiguration.fullPath);
  router.routerDelegate.addListener(onRoute);
  ref.onDispose(() => router.routerDelegate.removeListener(onRoute));
  return router;
});

/// Routes reachable without being signed in.
const publicRoutes = {
  '/splash',
  '/onboarding',
  '/login',
  '/register',
  '/forgot-password',
};

/// Sends signed-out users to the login screen from any protected route.
@visibleForTesting
String? authRedirect(AuthStatus status, String location) {
  if (status == AuthStatus.unauthenticated &&
      !publicRoutes.contains(location)) {
    return '/login';
  }
  return null;
}

abstract final class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter create(ValueListenable<AuthStatus> authStatus) => GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: authStatus,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => ForgotPasswordScreen(
          initialEmail: state.extra as String? ?? '',
        ),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => _AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => motionTabPage(
              key: state.pageKey,
              child: const DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/accounts',
            pageBuilder: (context, state) => motionTabPage(
              key: state.pageKey,
              child: const AccountsScreen(),
            ),
          ),
          GoRoute(
            path: '/assistant',
            pageBuilder: (context, state) => motionTabPage(
              key: state.pageKey,
              child: const AssistantScreen(),
            ),
          ),
          GoRoute(
            path: '/budgets',
            pageBuilder: (context, state) => motionTabPage(
              key: state.pageKey,
              child: const BudgetsScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => motionTabPage(
              key: state.pageKey,
              child: const SettingsScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/accounts/:id',
        builder: (context, state) => AccountDetailScreen(
          accountId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const TransactionsScreen(),
      ),
      GoRoute(
        path: '/transactions/:id',
        builder: (context, state) => TransactionDetailScreen(
          transactionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/insights',
        builder: (context, state) => const InsightsScreen(),
      ),
      GoRoute(
        path: '/clarifications',
        builder: (context, state) => const ClarificationsScreen(),
      ),
      GoRoute(
        path: '/goals',
        builder: (context, state) => const GoalsScreen(),
      ),
      GoRoute(
        path: '/goals/:id',
        builder: (context, state) => GoalDetailScreen(
          goalId: state.pathParameters['id']!,
        ),
      ),
    ],
    redirect: (context, state) =>
        authRedirect(authStatus.value, state.matchedLocation),
  );
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.child});

  final Widget child;

  int _locationToIndex(String location) {
    if (location.startsWith('/accounts')) return 1;
    if (location.startsWith('/assistant')) return 2;
    if (location.startsWith('/budgets')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location =
        GoRouterState.of(context).matchedLocation;
    final currentIndex = _locationToIndex(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/');
            case 1:
              context.go('/accounts');
            case 2:
              context.go('/assistant');
            case 3:
              context.go('/budgets');
            case 4:
              context.go('/settings');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Accounts',
          ),
          NavigationDestination(
            icon: Icon(Icons.mic_outlined),
            selectedIcon: Icon(Icons.mic),
            label: 'Assistant',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Budgets',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}


