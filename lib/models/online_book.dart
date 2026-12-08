import '../core/constants.dart';

/// Resultado de una busqueda en la API de Open Library
/// (https://openlibrary.org/search.json). Es un modelo de solo lectura que
/// luego se puede convertir en un libro del inventario.
class OnlineBook {
  final String title;
  final String author;
  final String publisher;
  final int? year;
  final String classification;

  const OnlineBook({
    required this.title,
    required this.author,
    required this.publisher,
    required this.year,
    required this.classification,
  });

  /// Procesa un elemento del arreglo `docs` de la respuesta JSON.
  /// Los campos pueden venir ausentes, por eso cada uno tiene un valor por defecto.
  factory OnlineBook.fromJson(Map<String, dynamic> j) {
    String first(dynamic list, String fallback) {
      if (list is List && list.isNotEmpty) return list.first.toString();
      return fallback;
    }

    final subjects = (j['subject'] is List)
        ? (j['subject'] as List).map((e) => e.toString()).toList()
        : <String>[];

    return OnlineBook(
      title: (j['title'] ?? 'Sin título').toString(),
      author: first(j['author_name'], 'Autor desconocido'),
      publisher: first(j['publisher'], 'Editorial no indicada'),
      year: j['first_publish_year'] is int ? j['first_publish_year'] as int : null,
      classification: classify(subjects),
    );
  }

  /// Asigna una de las clasificaciones de la app segun las materias del libro.
  static String classify(List<String> subjects) {
    final text = subjects.join(' ').toLowerCase();
    bool has(List<String> words) => words.any(text.contains);

    if (has(['computer', 'programming', 'software', 'algorithm'])) return 'Computación';
    if (has(['mathematic', 'algebra', 'geometry', 'calculus'])) return 'Matemáticas';
    if (has(['science', 'physics', 'chemistry', 'biology', 'nature'])) return 'Ciencias naturales';
    if (has(['social', 'politic', 'sociology', 'psychology', 'economics'])) return 'Ciencias sociales';
    if (has(['fiction', 'novel', 'poetry', 'literature', 'fantasy', 'stories'])) return 'Literatura';
    if (has(['history', 'war', 'biography'])) return 'Historia';
    if (has(['art', 'design', 'music', 'architecture'])) return 'Arte y diseño';
    if (has(['philosoph', 'ethic', 'religion'])) return 'Filosofía';
    if (has(['business', 'management', 'marketing', 'finance'])) return 'Negocios';
    return AppConstants.classifications.last; // General
  }

  /// La API solo da el anio; se usa el 1 de enero como fecha de edicion.
  DateTime get editionDate => DateTime(year ?? DateTime.now().year, 1, 1);
}
