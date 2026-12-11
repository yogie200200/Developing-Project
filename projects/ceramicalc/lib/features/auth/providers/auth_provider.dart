// lib/features/auth/providers/auth_provider.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../../../shared/models/user_model.dart';

// Provider untuk instance AuthService — dibuat sekali, dipakai di mana saja
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// StreamProvider: otomatis rebuild widget saat status login berubah
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// Provider turunan: konversi Firebase User → UserModel kita
// Hanya punya nilai kalau user sedang login
final currentUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.whenData((user) {
    if (user == null) return null;
    return UserModel.fromFirebase(user);
  }).value;
});