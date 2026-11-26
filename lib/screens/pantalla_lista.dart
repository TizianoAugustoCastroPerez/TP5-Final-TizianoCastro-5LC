import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/firebase_providers.dart';
import '../widgets/imagen_videojuego.dart';

class PantallaLista extends ConsumerWidget {
  const PantallaLista({super.key});

  Future<void> _cerrarSesion(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(firebaseAuthProvider).signOut();
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo cerrar sesión: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videojuegos = ref.watch(videojuegosProvider);
    final nombre = ref.watch(authStateProvider).value?.displayName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi colección'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () => _cerrarSesion(context, ref),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: videojuegos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorLista(
          mensaje: 'No se pudo cargar la colección: $error',
          onReintentar: () => ref.invalidate(videojuegosProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return _ColeccionVacia(nombre: nombre);
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(videojuegosProvider);
              await ref.read(videojuegosProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final videojuego = items[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ImagenVideojuego(
                      url: videojuego.imagenUrl,
                      height: 72,
                      width: 72,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    title: Text(
                      videojuego.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${videojuego.genero} · ${videojuego.plataforma}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.goNamed(
                      'detalle',
                      pathParameters: {'id': videojuego.id},
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed('agregar'),
        icon: const Icon(Icons.add),
        label: const Text('Agregar juego'),
      ),
    );
  }
}

class _ColeccionVacia extends StatelessWidget {
  const _ColeccionVacia({this.nombre});

  final String? nombre;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videogame_asset_off_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              nombre == null ? 'Tu colección está vacía' : '¡Hola, $nombre!',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Agregá tu primer videojuego con el botón de abajo.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorLista extends StatelessWidget {
  const _ErrorLista({required this.mensaje, required this.onReintentar});

  final String mensaje;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
