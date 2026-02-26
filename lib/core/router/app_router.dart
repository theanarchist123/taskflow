import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskflow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taskflow/features/auth/presentation/screens/splash_screen.dart';
import 'package:taskflow/features/auth/presentation/screens/auth_screen.dart';
import 'package:taskflow/features/tasks/presentation/screens/home_screen.dart';
import 'package:taskflow/features/tasks/presentation/screens/task_detail_screen.dart';
import 'package:taskflow/features/tasks/presentation/screens/task_form_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final authState = context.read<AuthBloc>().state;
      final isAuthenticated = authState is AuthAuthenticated;
      final isSplash = state.matchedLocation == '/splash';
      final isAuthRoute = state.matchedLocation == '/auth';

      if (isSplash) return null;
      if (!isAuthenticated && !isAuthRoute) return '/auth';
      if (isAuthenticated && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (_, __) => const AuthScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/task/new',
        name: 'taskNew',
        builder: (_, __) => const TaskFormScreen(),
      ),
      GoRoute(
        path: '/task/:id',
        name: 'taskDetail',
        builder: (context, state) {
          final taskId = state.pathParameters['id']!;
          return TaskDetailScreen(taskId: taskId);
        },
      ),
      GoRoute(
        path: '/task/:id/edit',
        name: 'taskEdit',
        builder: (context, state) {
          final taskId = state.pathParameters['id']!;
          return TaskFormScreen(taskId: taskId);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Route not found: ${state.error}'),
      ),
    ),
  );
}
