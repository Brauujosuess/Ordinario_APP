import 'constants.dart';

/// Reglas de validacion de los formularios. Cada funcion devuelve `null`
/// cuando el valor es valido o el mensaje de error que se muestra al usuario.
class Validators {
  static final RegExp _emailRe =
      RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

  static String? required(String? v, {String campo = 'Este campo'}) {
    if (v == null || v.trim().isEmpty) return '$campo es obligatorio';
    return null;
  }

  static String? name(String? v) {
    final r = required(v, campo: 'El nombre');
    if (r != null) return r;
    if (v!.trim().length < 3) return 'El nombre debe tener al menos 3 caracteres';
    return null;
  }

  static String? email(String? v) {
    final r = required(v, campo: 'El correo');
    if (r != null) return r;
    if (!_emailRe.hasMatch(v!.trim())) {
      return 'Escribe un correo válido (ej. nombre@correo.com)';
    }
    return null;
  }

  /// Contrasena: minimo 8 caracteres, con al menos una letra y un numero.
  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'La contraseña es obligatoria';
    if (v.length < 8) return 'Mínimo 8 caracteres';
    if (!RegExp(r'[A-Za-z]').hasMatch(v)) return 'Debe incluir al menos una letra';
    if (!RegExp(r'\d').hasMatch(v)) return 'Debe incluir al menos un número';
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Confirma tu contraseña';
    if (v != original) return 'Las contraseñas no coinciden';
    return null;
  }

  static String? bookTitle(String? v) {
    final r = required(v, campo: 'El título');
    if (r != null) return r;
    final t = v!.trim();
    if (t.length < 2) return 'El título debe tener al menos 2 caracteres';
    if (t.length > 120) return 'El título no puede pasar de 120 caracteres';
    return null;
  }

  static String? author(String? v) {
    final r = required(v, campo: 'El autor');
    if (r != null) return r;
    final t = v!.trim();
    if (t.length < 3) return 'El autor debe tener al menos 3 caracteres';
    // Un nombre de autor no debe ser solo numeros o simbolos.
    if (!RegExp(r'[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]').hasMatch(t)) {
      return 'El autor debe contener letras';
    }
    if (RegExp(r'\d').hasMatch(t)) return 'El autor no debe contener números';
    return null;
  }

  static String? publisher(String? v) => required(v, campo: 'La editorial');

  static String? classification(String? v) {
    if (v == null || v.isEmpty) return 'Selecciona una clasificación';
    if (!AppConstants.classifications.contains(v)) return 'Clasificación no válida';
    return null;
  }

  static String? editionDate(DateTime? d) {
    if (d == null) return 'Selecciona la fecha de edición';
    if (d.isAfter(DateTime.now())) return 'La fecha no puede ser futura';
    if (d.year < 1450) return 'Fecha demasiado antigua (imprenta: 1450)';
    return null;
  }
}
