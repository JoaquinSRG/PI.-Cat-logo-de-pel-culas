import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/movie_firebase_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final MovieFirebaseService _movieService = MovieFirebaseService();
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _anioController = TextEditingController();
  final TextEditingController _directorController = TextEditingController();
  final TextEditingController _generoController = TextEditingController();
  final TextEditingController _sinopsisController = TextEditingController();
  final TextEditingController _imagenUrlController = TextEditingController();

  @override
  void dispose() {
    _tituloController.dispose();
    _anioController.dispose();
    _directorController.dispose();
    _generoController.dispose();
    _sinopsisController.dispose();
    _imagenUrlController.dispose();
    super.dispose();
  }

  Future<void> _addMovie() async {
    if (_tituloController.text.isEmpty ||
        _anioController.text.isEmpty ||
        _directorController.text.isEmpty ||
        _generoController.text.isEmpty ||
        _sinopsisController.text.isEmpty) {
      _showMessage('Por favor completa todos los campos');
      return;
    }

    try {
      final movie = Movie(
        titulo: _tituloController.text.trim(),
        anio: int.parse(_anioController.text.trim()),
        director: _directorController.text.trim(),
        genero: _generoController.text.trim(),
        sinopsis: _sinopsisController.text.trim(),
        imagenUrl: _imagenUrlController.text.trim(),
      );

      await _movieService.addMovie(movie);

      _clearControllers();

      if (mounted) {
        Navigator.pop(context);
        _showMessage('¡Película agregada exitosamente!');
      }
    } catch (e) {
      _showMessage('Error al agregar película: $e');
    }
  }

  Future<void> _updateMovie(Movie movie) async {
    _tituloController.text = movie.titulo;
    _anioController.text = movie.anio.toString();
    _directorController.text = movie.director;
    _generoController.text = movie.genero;
    _sinopsisController.text = movie.sinopsis;
    _imagenUrlController.text = movie.imagenUrl;

    await _showMovieDialog(
      title: 'Actualizar Película',
      confirmText: 'Actualizar',
      onConfirm: () async {
        try {
          final updatedMovie = Movie(
            id: movie.id,
            titulo: _tituloController.text.trim(),
            anio: int.parse(_anioController.text.trim()),
            director: _directorController.text.trim(),
            genero: _generoController.text.trim(),
            sinopsis: _sinopsisController.text.trim(),
            imagenUrl: _imagenUrlController.text.trim(),
            createdAt: movie.createdAt,
          );

          await _movieService.updateMovie(movie.id!, updatedMovie);

          _clearControllers();

          if (mounted) {
            Navigator.pop(context);
            _showMessage('¡Película actualizada exitosamente!');
          }
        } catch (e) {
          _showMessage('Error al actualizar película: $e');
        }
      },
    );
  }

  Future<void> _deleteMovie(String id, String titulo) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de eliminar "$titulo"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _movieService.deleteMovie(id);
        _showMessage('Película eliminada');
      } catch (e) {
        _showMessage('Error al eliminar película: $e');
      }
    }
  }

  Future<void> _showMovieDialog({
    String title = 'Agregar Película',
    String confirmText = 'Agregar',
    required VoidCallback onConfirm,
  }) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _anioController,
                decoration: const InputDecoration(
                  labelText: 'Año',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _directorController,
                decoration: const InputDecoration(
                  labelText: 'Director',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _generoController,
                decoration: const InputDecoration(
                  labelText: 'Género',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _sinopsisController,
                decoration: const InputDecoration(
                  labelText: 'Sinopsis',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _imagenUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL de la imagen',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _clearControllers();
              Navigator.pop(context);
            },
            child: const Text('Cancelar'),
          ),
          FilledButton(onPressed: onConfirm, child: Text(confirmText)),
        ],
      ),
    );
  }

  void _clearControllers() {
    _tituloController.clear();
    _anioController.clear();
    _directorController.clear();
    _generoController.clear();
    _sinopsisController.clear();
    _imagenUrlController.clear();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administración de Películas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: StreamBuilder<List<Movie>>(
        stream: _movieService.getMoviesStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando películas...'),
                ],
              ),
            );
          }

          final movies = snapshot.data ?? [];

          if (movies.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.movie_outlined, size: 96, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No hay películas registradas',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Toca el botón + para agregar una',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: ListTile(
                  leading: movie.imagenUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            movie.imagenUrl,
                            width: 50,
                            height: 75,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 50,
                                height: 75,
                                color: Colors.grey[300],
                                child: const Icon(Icons.movie, size: 30),
                              );
                            },
                          ),
                        )
                      : Container(
                          width: 50,
                          height: 75,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.movie, size: 30),
                        ),
                  title: Text(
                    movie.titulo,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${movie.anio} • ${movie.director}'),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Editar'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text(
                              'Eliminar',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') {
                        _updateMovie(movie);
                      } else if (value == 'delete') {
                        _deleteMovie(movie.id!, movie.titulo);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _clearControllers();
          _showMovieDialog(
            title: 'Agregar Película',
            confirmText: 'Agregar',
            onConfirm: _addMovie,
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Agregar Película'),
      ),
    );
  }
}
