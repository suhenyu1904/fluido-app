import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/enums/user_sub_role.dart';
import '../../presentation/auth/bloc/auth_bloc.dart';
import '../../presentation/auth/bloc/auth_state.dart';
import '../../presentation/auth/screens/login_screen.dart';
import '../../presentation/auth/screens/register_screen.dart';
import '../../presentation/auth/screens/select_sub_role_screen.dart';
import '../../presentation/auth/screens/splash_screen.dart';
import '../../presentation/dashboard/admin_dashboard.dart';
import '../../presentation/dashboard/athlete_dashboard.dart';
import '../../presentation/dashboard/heart_dashboard.dart';
import '../../presentation/dashboard/hemodialysis_dashboard.dart';

class AppRouter {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const selectSubRole = '/select-sub-role';
  static const adminDashboard = '/dashboard/admin';
  static const athleteDashboard = '/dashboard/athlete';
  static const hemodialysisDashboard = '/dashboard/hemodialysis';
  static const heartDashboard = '/dashboard/heart';

  static String dashboardRouteForSubRole(UserSubRole subRole) {
    switch (subRole) {
      case UserSubRole.athlete:
        return athleteDashboard;
      case UserSubRole.hemodialysis:
        return hemodialysisDashboard;
      case UserSubRole.heart:
        return heartDashboard;
      case UserSubRole.admin:
        return adminDashboard;
    }
  }

  static GoRouter createRouter(BuildContext context) {
    return GoRouter(
      initialLocation: splash,
      redirect: (context, state) {
        final authState = context.read<AuthBloc>().state;
        final location = state.uri.path;

        final isOnAuth =
            location == login ||
            location == register ||
            location == splash ||
            location == selectSubRole;

        if (authState is AuthAuthenticated) {
          if (isOnAuth) {
            // Redirect ke dashboard berdasarkan subRole
            return dashboardRouteForSubRole(authState.user.subRole);
          }
        }

        if (authState is AuthGoogleUserNeedsSubRole) {
          if (location != selectSubRole) return selectSubRole;
        }

        if (authState is AuthUnauthenticated) {
          if (!isOnAuth) return login;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: splash,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(path: login, builder: (context, state) => const LoginScreen()),
        GoRoute(
          path: register,
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: selectSubRole,
          builder: (context, state) => const SelectSubRoleScreen(),
        ),
        GoRoute(
          path: adminDashboard,
          builder: (context, state) => const AdminDashboard(),
        ),
        GoRoute(
          path: athleteDashboard,
          builder: (context, state) => const AthleteDashboard(),
        ),
        GoRoute(
          path: hemodialysisDashboard,
          builder: (context, state) => const HemodialysisDashboard(),
        ),
        GoRoute(
          path: heartDashboard,
          builder: (context, state) => const HeartDashboard(),
        ),
      ],
    );
  }
}
