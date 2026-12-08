/// Libro del inventario de la biblioteca (tabla `books`).
class Book {
  final int? id;
  final String title;
  final String author;
  final String publisher;
  final String classification;
  final DateTime editionDate;

  const Book({
    this.id,
    required this.title,
    required this.author,
    required this.publisher,
    required this.classification,
    required this.editionDate,
  });

  Book copyWith({
    int? id,
    String? title,
    String? author,
    String? publisher,
    String? classification,
    DateTime? editionDate,
  }) =>
      Book(
        id: id ?? this.id,
        title: title ?? this.title,
        author: author ?? this.author,
        publisher: publisher ?? this.publisher,
        classification: classification ?? this.classification,
        editionDate: editionDate ?? this.editionDate,
      );

  /// Convierte el objeto a un mapa para guardarlo en SQLite.
  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'author': author,
        'publisher': publisher,
        'classification': classification,
        'edition_date': editionDate.toIso8601String(),
      };

  /// Reconstruye un libro a partir de una fila de SQLite.
  factory Book.fromMap(Map<String, Object?> m) => Book(
        id: m['id'] as int?,
        title: m['title'] as String,
        author: m['author'] as String,
        publisher: m['publisher'] as String,
        classification: m['classification'] as String,
        editionDate: DateTime.parse(m['edition_date'] as String),
      );
}
