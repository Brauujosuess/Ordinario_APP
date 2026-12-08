/// Constantes compartidas por toda la aplicacion.
class AppConstants {
  static const String appName = 'Biblioteca BJUS';

  /// Usuario de prueba que se crea la primera vez que se abre la app.
  static const String demoEmail = 'admin@biblioteca.mx';
  static const String demoPassword = 'Biblioteca123';
  static const String demoName = 'Administrador';

  /// Clasificaciones disponibles (basadas en las grandes areas del conocimiento).
  static const List<String> classifications = [
    'Computación',
    'Matemáticas',
    'Ciencias naturales',
    'Ciencias sociales',
    'Literatura',
    'Historia',
    'Arte y diseño',
    'Filosofía',
    'Negocios',
    'General',
  ];

  /// Intentos fallidos permitidos antes de bloquear el acceso temporalmente.
  static const int maxLoginAttempts = 5;
  static const Duration lockDuration = Duration(seconds: 30);
}
