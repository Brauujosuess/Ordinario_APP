import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/ui_helpers.dart';
import '../models/book.dart';
import 'book_form_screen.dart';

/// Detalle de un libro con las acciones Editar y Eliminar.
class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.bookId});

  final int bookId;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  Book? _book;
  bool _loading = true;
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
    super.dispose();
  }

  Future<void> _load() async {
    final b = await _scope!.books.getById(widget.bookId);
    if (!mounted) return;
    setState(() {
      _book = b;
      _loading = false;
    });
  }

  Future<void> _delete() async {
    final b = _book!;
    final ok = await UiHelpers.confirm(
      context,
      title: 'Eliminar libro',
      message: '¿Seguro que quieres eliminar "${b.title}"?',
      confirmText: 'Eliminar',
      danger: true,
    );
    if (!ok || !mounted) return;
    final scope = _scope!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await scope.books.delete(b.id!);
      scope.notifyBooksChanged();
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle_outline_rounded, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text('Libro eliminado')),
          ]),
          backgroundColor: const Color(0xFF2E7D5B),
          action: SnackBarAction(
            label: 'DESHACER',
            textColor: Colors.white,
            onPressed: () async {
              await scope.books.restore(b);
              scope.notifyBooksChanged();
            },
          ),
        ));
    } catch (_) {
      if (mounted) UiHelpers.showSnack(context, 'No se pudo eliminar el libro', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final b = _book;
    if (b == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Este libro ya no existe')));
    }
    final color = UiHelpers.classificationColor(b.classification);
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del libro')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 92,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(UiHelpers.classificationIcon(b.classification), color: Colors.white, size: 36),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(b.author, style: const TextStyle(fontSize: 15)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _Row(icon: Icons.business_rounded, label: 'Editorial', value: b.publisher),
                const Divider(height: 1),
                _Row(icon: Icons.category_outlined, label: 'Clasificación', value: b.classification),
                const Divider(height: 1),
                _Row(icon: Icons.event_rounded, label: 'Fecha de edición', value: UiHelpers.formatDate(b.editionDate)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Editar'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => BookFormScreen(book: b)),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              side: BorderSide(color: Theme.of(context).colorScheme.error),
            ),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Eliminar'),
            onPressed: _delete,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label, style: const TextStyle(fontSize: 12.5, color: Colors.black54)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w600)),
    );
  }
}
