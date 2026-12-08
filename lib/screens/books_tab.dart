import 'dart:async';

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/constants.dart';
import '../core/ui_helpers.dart';
import '../models/book.dart';
import '../widgets/book_card.dart';
import '../widgets/state_views.dart';
import 'book_detail_screen.dart';

/// Listado del inventario con busqueda, filtro por clasificacion y
/// eliminacion deslizando una tarjeta hacia la izquierda.
class BooksTab extends StatefulWidget {
  const BooksTab({super.key});

  @override
  State<BooksTab> createState() => _BooksTabState();
}

class _BooksTabState extends State<BooksTab> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  List<Book> _books = [];
  String _query = '';
  String? _filter;
  bool _loading = true;
  String? _error;
  AppScope? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scope == null) {
      _scope = AppScope.of(context);
      _scope!.dataVersion.addListener(_load);
      _load();
    }
  }

  @override
  void dispose() {
    _scope?.dataVersion.removeListener(_load);
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await _scope!.books.getAll(query: _query, classification: _filter);
      if (!mounted) return;
      setState(() {
        _books = list;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'No se pudo leer la base de datos local.';
      });
    }
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _query = v;
      _load();
    });
  }

  Future<bool> _confirmDelete(Book b) async {
    final ok = await UiHelpers.confirm(
      context,
      title: 'Eliminar libro',
      message: '¿Seguro que quieres eliminar "${b.title}"? Esta acción se puede deshacer unos segundos.',
      confirmText: 'Eliminar',
      danger: true,
    );
    if (!ok) return false;
    final scope = _scope!;
    try {
      await scope.books.delete(b.id!);
    } catch (_) {
      if (mounted) UiHelpers.showSnack(context, 'No se pudo eliminar el libro', error: true);
      return false;
    }
    scope.notifyBooksChanged();
    if (mounted) {
      UiHelpers.showSnack(
        context,
        'Libro eliminado',
        action: SnackBarAction(
          label: 'DESHACER',
          textColor: Colors.white,
          onPressed: () async {
            await scope.books.restore(b);
            scope.notifyBooksChanged();
          },
        ),
      );
    }
    return false; // la lista se recarga sola con notifyBooksChanged
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Inventario', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(
                controller: _searchCtrl,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Buscar por título, autor o editorial',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            _query = '';
                            _load();
                            setState(() {});
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Todos'),
                  selected: _filter == null,
                  onSelected: (_) {
                    _filter = null;
                    _load();
                    setState(() {});
                  },
                ),
              ),
              for (final c in AppConstants.classifications)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: _filter == c,
                    onSelected: (_) {
                      _filter = _filter == c ? null : c;
                      _load();
                      setState(() {});
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _body()),
      ],
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return StateView(
        icon: Icons.storage_rounded,
        title: 'Algo salió mal',
        message: _error!,
        actionLabel: 'Reintentar',
        onAction: _load,
        isError: true,
      );
    }
    if (_books.isEmpty) {
      final filtering = _query.isNotEmpty || _filter != null;
      return StateView(
        icon: filtering ? Icons.search_off_rounded : Icons.menu_book_rounded,
        title: filtering ? 'Sin resultados' : 'Aún no hay libros',
        message: filtering
            ? 'Prueba con otro texto o quita el filtro de clasificación.'
            : 'Toca "Agregar libro" para registrar el primero.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        itemCount: _books.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final b = _books[i];
          return Dismissible(
            key: ValueKey('book_${b.id}'),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => _confirmDelete(b),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.delete_rounded, color: Colors.white),
            ),
            child: BookCard(
              book: b,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: b.id!)),
              ),
            ),
          );
        },
      ),
    );
  }
}
