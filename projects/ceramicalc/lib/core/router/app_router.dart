// lib/core/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import 'package:ceramicalc/features/dashboard/screen/home_screen.dart';

// Nama route sebagai konstanta — hindari typo string di seluruh app
class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const home = '/home';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Kita "dengarkan" status auth untuk trigger redirect
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    // redirect dipanggil setiap kali navigasi terjadi
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final isLoggedIn = authState.valueOrNull != null;
      final currentPath = state.matchedLocation;

      // Kalau Firebase masih loading, tetap di splash
      if (isLoading) return AppRoutes.splash;

      // Kalau belum login dan tidak di halaman login → ke login
      if (!isLoggedIn && currentPath != AppRoutes.login) {
        return AppRoutes.login;
      }

      // Kalau sudah login tapi masih di splash/login → ke home
      if (isLoggedIn &&
          (currentPath == AppRoutes.splash ||
              currentPath == AppRoutes.login)) {
        return AppRoutes.home;
      }

      // Tidak perlu redirect
      return null;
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
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
});