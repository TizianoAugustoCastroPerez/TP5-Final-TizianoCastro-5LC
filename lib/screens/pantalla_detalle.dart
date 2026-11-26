import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/firebase_providers.dart';
import '../widgets/imagen_videojuego.dart';

class PantallaDetalle extends ConsumerWidget {
  const PantallaDetalle({required this.videojuegoId, super.key});

  final String videojuegoId;

  Future<void> _eliminar(BuildContext context, WidgetRef ref) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar videojuego'),
        content: const Text(
          'Esta acción eliminará el videojuego de tu colección. ¿Querés continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !context.mounted) return;

    try {
      await ref.read(videojuegosRepositoryProvider).eliminar(videojuegoId);
      if (context.mounted) context.goNamed('lista');
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo eliminar el videojuego: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videojuego = ref.watch(videojuegoProvider(videojuegoId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Volver a la lista',
          onPressed: () => context.goNamed('lista'),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Detalle'),
        actions: [
          videojuego.whenOrNull(
                data: (item) => item == null
                    ? null
                    : IconButton(
                        tooltip: 'Editar',
                        onPressed: () => context.pushNamed(
                          'agregar',
                          extra: item,
                        ),
                        icon: const Icon(Icons.edit_outlined),
                      ),
              ) ??
              const SizedBox.shrink(),
          videojuego.whenOrNull(
                data: (item) => item == null
                    ? null
                    : IconButton(
                        tooltip: 'Eliminar',
                        onPressed: () => _eliminar(context, ref),
                        icon: const Icon(Icons.delete_outline),
                      ),
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: videojuego.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('No se pudo cargar el videojuego: $error'),
          ),
        ),
        data: (item) {
          if (item == null) {
            return const Center(child: Text('El videojuego ya no existe.'));
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Hero(
                tag: 'videojuego-${item.id}',
                child: ImagenVideojuego(
                  url: item.imagenUrl,
                  height: 260,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              const SizedBox(height: 24),
              Text(item.titulo, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(item.descripcion),
              const SizedBox(height: 24),
              _DatoVideojuego(etiqueta: 'Género', valor: item.genero),
              const SizedBox(height: 12),
              _DatoVideojuego(etiqueta: 'Plataforma', valor: item.plataforma),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => context.pushNamed('agregar', extra: item),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar videojuego'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _eliminar(context, ref),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Eliminar videojuego'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => context.goNamed('lista'),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver a la lista'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DatoVideojuego extends StatelessWidget {
  const _DatoVideojuego({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(etiqueta, style: Theme.of(context).textTheme.labelLarge),
        subtitle: Text(valor),
      ),
    );
  }
}
