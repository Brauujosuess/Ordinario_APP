import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import 'database_helper.dart';

/// Acceso a la tabla de usuarios.
class UserRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<AppUser?> findByEmail(String email) async {
    final db = await _db;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<AppUser?> findById(int id) async {
    final db = await _db;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<int> insert(AppUser u) async {
    final db = await _db;
    final map = u.toMap()..remove('id');
    return db.insert('users', map);
  }
}
