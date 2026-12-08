import 'package:flutter/widgets.dart';

import 'data/book_repository.dart';
import 'services/auth_service.dart';
import 'services/open_library_service.dart';

/// Contenedor de dependencias compartidas (servicios y repositorios) al que se
/// accede desde cualquier pantalla con `AppScope.of(context)`.
class AppScope extends InheritedWidget {
  AppScope({
    super.key,
    required super.child,
    AuthService? auth,
    BookRepository? books,
    OpenLibraryService? api,
  })  : auth = auth ?? AuthService(),
        books = books ?? BookRepository(),
        api = api ?? OpenLibraryService();

  final AuthService auth;
  final BookRepository books;
  final OpenLibraryService api;

  /// Se incrementa cada vez que cambia el inventario para que las pantallas
  /// abiertas (inicio, listado) se actualicen solas.
  final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

  void notifyBooksChanged() => dataVersion.value++;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No hay un AppScope en el arbol de widgets');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
