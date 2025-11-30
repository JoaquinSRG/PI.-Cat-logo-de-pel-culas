import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/movie.dart';

class MovieFirebaseService {
  final CollectionReference moviesCollection = FirebaseFirestore.instance
      .collection('movies');

  // Obtener stream de películas
  Stream<List<Movie>> getMoviesStream() {
    return moviesCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => Movie.fromFirestore(doc)).toList();
        });
  }

  // Agregar película
  Future<void> addMovie(Movie movie) async {
    try {
      await moviesCollection.add(movie.toFirestore());
    } catch (e) {
      throw Exception('Error al agregar película: $e');
    }
  }

  // Actualizar película
  Future<void> updateMovie(String id, Movie movie) async {
    try {
      await moviesCollection.doc(id).update(movie.toFirestore());
    } catch (e) {
      throw Exception('Error al actualizar película: $e');
    }
  }

  // Eliminar película
  Future<void> deleteMovie(String id) async {
    try {
      await moviesCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Error al eliminar película: $e');
    }
  }

  // Obtener película por ID
  Future<Movie?> getMovieById(String id) async {
    try {
      final doc = await moviesCollection.doc(id).get();
      if (doc.exists) {
        return Movie.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener película: $e');
    }
  }
}
