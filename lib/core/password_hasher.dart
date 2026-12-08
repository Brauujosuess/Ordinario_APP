import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Las contrasenas nunca se guardan en texto plano: se guarda
/// SHA-256(salt + contrasena) junto con una sal aleatoria por usuario.
class PasswordHasher {
  static String newSalt() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt$password')).toString();

  static bool verify(String password, String salt, String expectedHash) =>
      hash(password, salt) == expectedHash;
}
