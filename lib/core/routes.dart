import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/feed/create_post_screen.dart';
import '../screens/events/event_detail_screen.dart';
import '../screens/events/create_event_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/search/search_screen.dart';
import '../core/constants.dart';

class AppRouter {
  static final _rootKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final auth = context.read<AuthProvider>();
      final isAuth = auth.status == AuthStatus.authenticated;
      final onAuth = state.uri.path.startsWith('/auth');
      final onSplash = state.uri.path == '/splash';

      if (onSplash) return null;
      if (!isAuth && !onAuth) return '/auth/login';
      if (isAuth && onAuth) return '/home';
      return null;
    },
    refreshListenable: _AuthNotifier(),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'create-post',
            builder: (_, __) => const CreatePostScreen(),
          ),
          GoRoute(
            path: 'create-event',
            builder: (_, __) => const CreateEventScreen(),
          ),
          GoRoute(
            path: 'event/:id',
            builder: (_, state) => EventDetailScreen(
              eventId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: 'chat/:chatId',
            builder: (_, state) => ChatScreen(
              chatId: state.pathParameters['chatId']!,
              otherUserId: state.extra as String? ?? '',
            ),
          ),
          GoRoute(
            path: 'profile/:userId',
            builder: (_, state) => ProfileScreen(
              userId: state.pathParameters['userId']!,
            ),
          ),
          GoRoute(
            path: 'search',
            builder: (_, __) => const SearchScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF080C14),
      body: Center(
        child: Text(
          'Page not found\n${state.error}',
          style: const TextStyle(color: Colors.white),
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}

class _AuthNotifier extends ChangeNotifier {}
