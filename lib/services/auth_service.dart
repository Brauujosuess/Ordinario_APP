import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../core/password_hasher.dart';
import '../data/user_repository.dart';
import '../models/app_user.dart';

/// Error de autenticacion con un mensaje listo para mostrar al usuario.
class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

/// Maneja el acceso controlado: registro, inicio de sesion, cierre de sesion,
/// persistencia de la sesion y bloqueo temporal tras varios intentos fallidos.
class AuthService extends ChangeNotifier {
  AuthService({UserRepository? repo}) : _repo = repo ?? UserRepository();

  static const _sessionKey = 'session_user_id';

  final UserRepository _repo;
  AppUser? _user;
  int _failedAttempts = 0;
  DateTime? _lockedUntil;

  AppUser? get currentUser => _user;
  bool get isLoggedIn => _user != null;

  /// Recupera la sesion guardada al abrir la app.
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_sessionKey);
    if (id != null) {
      _user = await _repo.findById(id);
      if (_user == null) await prefs.remove(_sessionKey);
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final now = DateTime.now();
    if (_lockedUntil != null && now.isBefore(_lockedUntil!)) {
      final secs = _lockedUntil!.difference(now).inSeconds + 1;
      throw AuthException('Demasiados intentos fallidos. Espera $secs s para volver a intentar.');
    }

    final user = await _repo.findByEmail(email);
    final ok = user != null && PasswordHasher.verify(password, user.salt, user.passwordHash);
    if (!ok) {
      _failedAttempts++;
      if (_failedAttempts >= AppConstants.maxLoginAttempts) {
        _lockedUntil = now.add(AppConstants.lockDuration);
        _failedAttempts = 0;
        throw AuthException(
            'Demasiados intentos fallidos. Acceso bloqueado ${AppConstants.lockDuration.inSeconds} segundos.');
      }
      // Mensaje generico: no revela si el correo existe o no.
      throw AuthException('Correo o contraseña incorrectos');
    }

    _failedAttempts = 0;
    _lockedUntil = null;
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, user.id!);
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    if (await _repo.findByEmail(email) != null) {
      throw AuthException('Ya existe una cuenta con ese correo');
    }
    final salt = PasswordHasher.newSalt();
    final id = await _repo.insert(AppUser(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      passwordHash: PasswordHasher.hash(password, salt),
      salt: salt,
    ));
    _user = await _repo.findById(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, id);
    notifyListeners();
  }

  Future<void> logout() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    notifyListeners();
  }
}
