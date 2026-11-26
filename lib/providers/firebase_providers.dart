import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/videojuego.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final videojuegosCollectionProvider = Provider<CollectionReference<Map<String, dynamic>>>(
  (ref) => ref.watch(firestoreProvider).collection('videojuegos'),
);

final videojuegosProvider = StreamProvider<List<Videojuego>>((ref) {
  return ref
      .watch(videojuegosCollectionProvider)
      .orderBy('titulo')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((document) => Videojuego.fromMap(document.id, document.data()))
            .toList(),
      );
});

final videojuegoProvider =
    StreamProvider.family<Videojuego?, String>((ref, id) {
  return ref
      .watch(videojuegosCollectionProvider)
      .doc(id)
      .snapshots()
      .map((document) {
        final data = document.data();
        return document.exists && data != null
            ? Videojuego.fromMap(document.id, data)
            : null;
      });
});

final videojuegosRepositoryProvider = Provider<VideojuegosRepository>(
  (ref) => VideojuegosRepository(ref.watch(videojuegosCollectionProvider)),
);

class VideojuegosRepository {
  VideojuegosRepository(this._collection);

  final CollectionReference<Map<String, dynamic>> _collection;

  Future<void> crear(Videojuego videojuego) async {
    final document = _collection.doc();
    await document.set(videojuego.copyWithId(document.id).toMap());
  }

  Future<void> actualizar(Videojuego videojuego) {
    return _collection.doc(videojuego.id).update(videojuego.toMap());
  }

  Future<void> eliminar(String id) {
    return _collection.doc(id).delete();
  }
}

extension on Videojuego {
  Videojuego copyWithId(String id) => Videojuego(
        id: id,
        titulo: titulo,
        descripcion: descripcion,
        imagenUrl: imagenUrl,
        genero: genero,
        plataforma: plataforma,
      );
}
