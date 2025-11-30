import 'package:cloud_firestore/cloud_firestore.dart';

class Movie {
  final String? id;
  final String titulo;
  final int anio;
  final String director;
  final String genero;
  final String sinopsis;
  final String imagenUrl;
  final DateTime createdAt;

  Movie({
    this.id,
    required this.titulo,
    required this.anio,
    required this.director,
    required this.genero,
    required this.sinopsis,
    required this.imagenUrl,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Movie.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Movie(
      id: doc.id,
      titulo: data['titulo'] ?? '',
      anio: data['anio'] ?? 2000,
      director: data['director'] ?? '',
      genero: data['genero'] ?? '',
      sinopsis: data['sinopsis'] ?? '',
      imagenUrl: data['imagenUrl'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'titulo': titulo,
      'anio': anio,
      'director': director,
      'genero': genero,
      'sinopsis': sinopsis,
      'imagenUrl': imagenUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Movie copyWith({
    String? id,
    String? titulo,
    int? anio,
    String? director,
    String? genero,
    String? sinopsis,
    String? imagenUrl,
    DateTime? createdAt,
  }) {
    return Movie(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      anio: anio ?? this.anio,
      director: director ?? this.director,
      genero: genero ?? this.genero,
      sinopsis: sinopsis ?? this.sinopsis,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Movie{ id: $id, titulo: $titulo, anio: $anio, director: $director }';
  }
}
