import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/videojuego.dart';
import '../providers/firebase_providers.dart';

class PantallaAgregar extends ConsumerStatefulWidget {
  const PantallaAgregar({this.videojuego, super.key});

  final Videojuego? videojuego;

  @override
  ConsumerState<PantallaAgregar> createState() => _PantallaAgregarState();
}

class _PantallaAgregarState extends ConsumerState<PantallaAgregar> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _descripcionController;
  late final TextEditingController _imagenController;
  late final TextEditingController _generoController;
  late final TextEditingController _plataformaController;
  bool _isLoading = false;

  bool get _estaEditando => widget.videojuego != null;

  @override
  void initState() {
    super.initState();
    final videojuego = widget.videojuego;
    _tituloController = TextEditingController(text: videojuego?.titulo ?? '');
    _descripcionController = TextEditingController(
      text: videojuego?.descripcion ?? '',
    );
    _imagenController = TextEditingController(
      text: videojuego?.imagenUrl ?? '',
    );
    _generoController = TextEditingController(text: videojuego?.genero ?? '');
    _plataformaController = TextEditingController(
      text: videojuego?.plataforma ?? '',
    );
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _imagenController.dispose();
    _generoController.dispose();
    _plataformaController.dispose();
    super.dispose();
  }

  String? _requerido(String? value) =>
      value?.trim().isNotEmpty == true ? null : 'Este campo es obligatorio.';

  String? _validarUrl(String? value) {
    final url = value?.trim() ?? '';
    if (url.isEmpty) return null;

    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Ingresá una URL válida (http o https).';
    }
    return null;
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final original = widget.videojuego;
    final videojuego = Videojuego(
      id: original?.id ?? '',
      titulo: _tituloController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      imagenUrl: _imagenController.text.trim(),
      genero: _generoController.text.trim(),
      plataforma: _plataformaController.text.trim(),
    );

    try {
      final repository = ref.read(videojuegosRepositoryProvider);
      if (_estaEditando) {
        await repository.actualizar(videojuego);
      } else {
        await repository.crear(videojuego);
      }
      if (mounted) context.pop();
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo ${_estaEditando ? 'actualizar' : 'guardar'} '
            'el videojuego: ${error.message ?? error.code}',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ocurrió un error al guardar: $error')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_estaEditando ? 'Editar videojuego' : 'Nuevo videojuego'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _tituloController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: _requerido,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: _requerido,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imagenController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL de imagen (opcional)',
                  hintText: 'Dejá vacío si no querés agregar una imagen',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
                validator: _validarUrl,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _generoController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Género',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                validator: _requerido,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _plataformaController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Plataforma',
                  prefixIcon: Icon(Icons.gamepad_outlined),
                ),
                validator: _requerido,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isLoading ? null : _guardar,
                icon: _isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_estaEditando ? 'Guardar cambios' : 'Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
