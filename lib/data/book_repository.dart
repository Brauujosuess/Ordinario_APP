import 'package:sqflite/sqflite.dart';

import '../models/book.dart';
import 'database_helper.dart';

/// Operaciones CRUD de libros sobre SQLite.
class BookRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  /// Lista todos los libros; permite filtrar por texto y por clasificacion.
  Future<List<Book>> getAll({String query = '', String? classification}) async {
    final db = await _db;
    final where = <String>[];
    final args = <Object?>[];
    if (query.trim().isNotEmpty) {
      where.add('(title LIKE ? OR author LIKE ? OR publisher LIKE ?)');
      final like = '%${query.trim()}%';
      args.addAll([like, like, like]);
    }
    if (classification != null) {
      where.add('classification = ?');
      args.add(classification);
    }
    final rows = await db.query(
      'books',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: 'title COLLATE NOCASE ASC',
    );
    return rows.map(Book.fromMap).toList();
  }

  Future<Book?> getById(int id) async {
    final db = await _db;
    final rows = await db.query('books', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Book.fromMap(rows.first);
  }

  /// Indica si ya existe un libro con el mismo titulo y autor
  /// (se ignora el libro [exceptId] al editar).
  Future<bool> exists(String title, String author, {int? exceptId}) async {
    final db = await _db;
    final rows = await db.query(
      'books',
      where: 'LOWER(title) = ? AND LOWER(author) = ? AND id != ?',
      whereArgs: [title.trim().toLowerCase(), author.trim().toLowerCase(), exceptId ?? -1],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<int> insert(Book b) async {
    final db = await _db;
    final map = b.toMap()..remove('id');
    return db.insert('books', map);
  }

  /// Vuelve a insertar un libro conservando su id (se usa en "Deshacer").
  Future<void> restore(Book b) async {
    final db = await _db;
    await db.insert('books', b.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Los libros agregados mas recientemente (para el panel de inicio).
  Future<List<Book>> getRecent({int limit = 3}) async {
    final db = await _db;
    final rows = await db.query('books', orderBy: 'id DESC', limit: limit);
    return rows.map(Book.fromMap).toList();
  }

  Future<int> update(Book b) async {
    final db = await _db;
    return db.update('books', b.toMap(), where: 'id = ?', whereArgs: [b.id]);
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> count() async {
    final db = await _db;
    return Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM books')) ?? 0;
  }

  /// Cantidad de libros agrupados por clasificacion (para el panel de inicio).
  Future<Map<String, int>> countByClassification() async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT classification, COUNT(*) AS total FROM books GROUP BY classification ORDER BY total DESC');
    return {for (final r in rows) r['classification'] as String: r['total'] as int};
  }
}
