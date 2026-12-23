import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/preview_accounts.dart';
import '../features/auth/recovery.dart';
import '../features/auth/registration.dart';
import '../features/auth/sign_in.dart';
import '../features/onboarding/splash.dart';
import '../features/onboarding/tour.dart';
import '../features/onboarding/welcome.dart';
import '../features/social/articles.dart';
import '../features/social/home.dart';
import '../features/social/inbox.dart';
import '../features/social/profiles.dart';
import '../features/social/publish.dart';
import 'theme.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/home',
        redirect: (_, _) =>
            ref.read(previewAccounts).signedIn ? null : '/sign-in',
        builder: (_, _) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'article/:id',
            builder: (_, state) => ArticleScreen(state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'member/:id',
            builder: (_, state) => ProfileScreen(state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'notifications',
            builder: (_, _) => const InboxScreen(),
          ),
          GoRoute(
            path: 'publish',
            builder: (_, state) =>
                PublishScreen(city: state.extra as int? ?? 0),
          ),
        ],
      ),
      GoRoute(
        path: '/',
        builder: (context, state) =>
            SplashScreen(onStart: () => context.push('/onboarding')),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) =>
            TourScreen(onFinish: () => context.push('/welcome')),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegistrationScreen(),
      ),
      GoRoute(
        path: '/recover',
        builder: (context, state) => const RecoveryScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class SprintXApp extends ConsumerWidget {
  const SprintXApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'SprintX',
      debugShowCheckedModeBanner: false,
      theme: sprintTheme,
      routerConfig: ref.watch(_routerProvider),
    );
  }
}
