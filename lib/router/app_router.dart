import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/videojuego.dart';
import '../providers/firebase_providers.dart';
import '../screens/pantalla_agregar.dart';
import '../screens/pantalla_detalle.dart';
import '../screens/pantalla_lista.dart';
import '../screens/pantalla_login.dart';
import '../screens/pantalla_registro.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen(authStateProvider, (previous, next) {
    refreshNotifier.refresh();
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final location = state.matchedLocation;

      if (authState.isLoading) {
        return location == '/' ? null : '/';
      }
      if (authState.hasError) {
        return location == '/error-sesion' ? null : '/error-sesion';
      }

      final isAuthenticated = authState.value != null;
      final isAuthPage = location == '/login' || location == '/registro';

      if (!isAuthenticated) {
        return location == '/login' || location == '/registro'
            ? null
            : '/login';
      }

      if (isAuthPage || location == '/') {
        return '/lista';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: '/error-sesion',
        builder: (context, state) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Consumer(
                builder: (context, ref, child) {
                  final error = ref.watch(authStateProvider).error;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'No se pudo verificar la sesión: $error',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => ref.invalidate(authStateProvider),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const PantallaLogin(),
      ),
      GoRoute(
        path: '/registro',
        name: 'registro',
        builder: (context, state) => const PantallaRegistro(),
      ),
      GoRoute(
        path: '/lista',
        name: 'lista',
        builder: (context, state) => const PantallaLista(),
      ),
      GoRoute(
        path: '/detalle/:id',
        name: 'detalle',
        builder: (context, state) =>
            PantallaDetalle(videojuegoId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/agregar',
        name: 'agregar',
        builder: (context, state) =>
            PantallaAgregar(videojuego: state.extra as Videojuego?),
      ),
    ],
  );
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}
