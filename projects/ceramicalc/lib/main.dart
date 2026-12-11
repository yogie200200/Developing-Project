// lib/main.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'firebase_options.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const ProviderScope(
      child: CeramiCalcApp(),
    ),
  );
}

class CeramiCalcApp extends ConsumerWidget {
  const CeramiCalcApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ambil router dari provider — dia sudah "mendengarkan" auth state
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'CeramiCalc',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5C6BC0)),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}