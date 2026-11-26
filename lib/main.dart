import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Object? initializationError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    initializationError = error;
  }
  runApp(
    ProviderScope(
      child: initializationError == null
          ? const VideojuegosApp()
          : _FirebaseInitializationError(error: initializationError),
    ),
  );
}

class VideojuegosApp extends ConsumerWidget {
  const VideojuegosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: "Tizi's GameStore",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF00E676),
          onPrimary: Colors.black,
          secondary: Color(0xFF00C853),
          onSecondary: Colors.black,
          error: Color(0xFFB3261E),
          onError: Colors.white,
          surface: Color(0xFFF1F8F3),
          onSurface: Colors.black,
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F8F3),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF00E676),
          foregroundColor: Colors.black,
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFFDDF5E5),
          surfaceTintColor: Colors.transparent,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF00E676),
          foregroundColor: Colors.black,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
        ),
      ),
      routerConfig: router,
    );
  }
}

class _FirebaseInitializationError extends StatelessWidget {
  const _FirebaseInitializationError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'No se pudo inicializar Firebase.\n'
              'Revisá la configuración de la plataforma y volvé a iniciar.\n\n'
              '$error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
