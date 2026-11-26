class Videojuego {
  const Videojuego({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.imagenUrl,
    required this.genero,
    required this.plataforma,
  });

  final String id;
  final String titulo;
  final String descripcion;
  final String imagenUrl;
  final String genero;
  final String plataforma;

  factory Videojuego.fromMap(String id, Map<String, dynamic> data) {
    return Videojuego(
      id: id,
      titulo: data['titulo'] as String? ?? '',
      descripcion: data['descripcion'] as String? ?? '',
      imagenUrl: data['imagenUrl'] as String? ?? '',
      genero: data['genero'] as String? ?? '',
      plataforma: data['plataforma'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'imagenUrl': imagenUrl,
      'genero': genero,
      'plataforma': plataforma,
    };
  }
}
