import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/splash/presentation/splash_page.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/signup_page.dart';
import '../features/auth/presentation/forgot_password_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/auth/presentation/verify_email_page.dart';
import '../features/profile/presentation/create_profile_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/signup', builder: (_, __) => const SignupPage()),
      GoRoute(path: '/forgot', builder: (_, __) => const ForgotPasswordPage()),
      GoRoute(path: '/home', builder: (_, __) => const HomePage()),

      GoRoute(
        path: '/create-profile',
        builder: (_, __) => const CreateProfilePage(),
      ),

      GoRoute(
        path: '/verify-email',
        builder: (context, state) {
          final email = (state.uri.queryParameters['email'] ?? 'your@lus.ac.bd')
              .trim();
          return VerifyEmailPage(email: email);
        },
      ),
    ],
  );
});
