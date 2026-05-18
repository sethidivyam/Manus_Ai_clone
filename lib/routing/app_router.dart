import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/providers/settings_provider.dart';
import '../presentation/screens/auth/api_key_screen.dart';
import '../presentation/screens/auth/welcome_screen.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/home/chat_screen.dart';
import '../presentation/screens/more/account_screen.dart';
import '../presentation/screens/more/more_screen.dart';
import '../presentation/screens/splash/splash_screen.dart';
import '../presentation/screens/upgrade/upgrade_screen.dart';
import 'routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final isLoggedIn = ref.watch(onboardingProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        pageBuilder: (context, state) => NoTransitionPage(
          child: SplashScreen(isLoggedIn: isLoggedIn),
        ),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        name: AppRoutes.welcomeName,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const WelcomeScreen(),
          transitionsBuilder: _fadeTransition,
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const HomeScreen(),
          transitionsBuilder: _fadeTransition,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.chatPath,
            name: AppRoutes.chatName,
            pageBuilder: (context, state) {
              final chatId = state.pathParameters['chatId']!;
              return CustomTransitionPage(
                child: ManusChatScreen(conversationId: chatId),
                transitionsBuilder: _slideUpTransition,
              );
            },
          ),
          GoRoute(
            path: AppRoutes.morePath,
            name: AppRoutes.moreName,
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const MoreScreen(),
              transitionsBuilder: _sharedAxisTransition,
            ),
          ),
          GoRoute(
            path: AppRoutes.upgradePath,
            name: AppRoutes.upgradeName,
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const UpgradeScreen(),
              transitionsBuilder: _slideUpTransition,
            ),
          ),
          GoRoute(
            path: AppRoutes.apikeyPath,
            name: AppRoutes.apikeyName,
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const ApiKeyScreen(),
              transitionsBuilder: _slideUpTransition,
            ),
          ),
          GoRoute(
            path: AppRoutes.accountPath,
            name: AppRoutes.accountName,
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const AccountScreen(),
              transitionsBuilder: _sharedAxisTransition,
            ),
          ),
        ],
      ),
    ],
  );
});

Widget _fadeTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  );
}

Widget _slideUpTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final slide = Tween<Offset>(
    begin: const Offset(0, 1.0),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

  return SlideTransition(position: slide, child: child);
}

Widget _sharedAxisTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final slide = Tween<Offset>(
    begin: const Offset(1.0, 0),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

  return SlideTransition(position: slide, child: child);
}
