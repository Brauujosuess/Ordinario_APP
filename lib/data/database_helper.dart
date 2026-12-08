import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/constants.dart';
import '../core/password_hasher.dart';

/// Abre (y crea la primera vez) la base de datos SQLite local `biblioteca.db`.
///
/// Tablas:
///  - users(id, name, email UNIQUE, password_hash, salt)
///  - books(id, title, author, publisher, classification, edition_date)
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'biblioteca.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE books(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        publisher TEXT NOT NULL,
        classification TEXT NOT NULL,
        edition_date TEXT NOT NULL
      )''');

    // Usuario de prueba para poder entrar la primera vez.
    final salt = PasswordHasher.newSalt();
    await db.insert('users', {
      'name': AppConstants.demoName,
      'email': AppConstants.demoEmail,
      'password_hash': PasswordHasher.hash(AppConstants.demoPassword, salt),
      'salt': salt,
    });

    // Algunos libros de ejemplo para que el listado no inicie vacio.
    const seed = [
      ['Programación avanzada', 'Juan Pérez', 'Alfaomega', 'Computación', '2021-03-15'],
      ['Cien años de soledad', 'Gabriel García Márquez', 'Editorial Sudamericana', 'Literatura', '1967-05-30'],
      ['Cálculo de una variable', 'James Stewart', 'Cengage Learning', 'Matemáticas', '2018-01-10'],
      ['Breve historia de México', 'Ignacio Solares', 'Planeta', 'Historia', '2015-09-01'],
      ['El arte de la guerra', 'Sun Tzu', 'Penguin Clásicos', 'Filosofía', '2009-06-20'],
    ];
    for (final b in seed) {
      await db.insert('books', {
        'title': b[0],
        'author': b[1],
        'publisher': b[2],
        'classification': b[3],
        'edition_date': DateTime.parse(b[4]).toIso8601String(),
      });
    }
  }
}
