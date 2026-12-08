import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/ui_helpers.dart';
import '../models/book.dart';
import '../widgets/book_card.dart';
import 'book_detail_screen.dart';
import 'book_form_screen.dart';

/// Panel de inicio: resumen del inventario y accesos rapidos.
class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key, required this.onGoToTab});

  final ValueChanged<int> onGoToTab;

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  int _total = 0;
  Map<String, int> _byClass = {};
  List<Book> _recent = [];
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
    final repo = _scope!.books;
    final total = await repo.count();
    final byClass = await repo.countByClassification();
    final recent = await repo.getRecent();
    if (!mounted) return;
    setState(() {
      _total = total;
      _byClass = byClass;
      _recent = recent;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = AppScope.of(context).auth.currentUser;
    final firstName = (user?.name ?? '').split(' ').first;
    final maxCount = _byClass.values.fold<int>(1, (a, b) => b > a ? b : a);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text('Hola, $firstName 👋',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Este es el resumen de tu biblioteca.', style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 18),
          // Tarjeta principal con el total de libros.
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [scheme.primary, const Color(0xFF1B2D50)]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
                  child: const Icon(Icons.library_books_rounded, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_loading ? '…' : '$_total',
                          style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white)),
                      Text('libros en el inventario · ${_byClass.length} clasificaciones',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // Accesos rapidos.
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.add_circle_rounded,
                  label: 'Agregar libro',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BookFormScreen())),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAction(icon: Icons.menu_book_rounded, label: 'Ver inventario', onTap: () => widget.onGoToTab(1)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAction(icon: Icons.travel_explore_rounded, label: 'Buscar en línea', onTap: () => widget.onGoToTab(2)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Libros por clasificación', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (_byClass.isEmpty && !_loading)
            const Text('Aún no hay libros registrados.', style: TextStyle(color: Colors.black54))
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (final e in _byClass.entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(UiHelpers.classificationIcon(e.key), size: 20, color: UiHelpers.classificationColor(e.key)),
                            const SizedBox(width: 10),
                            SizedBox(width: 118, child: Text(e.key, overflow: TextOverflow.ellipsis)),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: e.value / maxCount,
                                  minHeight: 10,
                                  backgroundColor: UiHelpers.classificationColor(e.key).withValues(alpha: 0.12),
                                  color: UiHelpers.classificationColor(e.key),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text('${e.value}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text('Agregados recientemente', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final b in _recent) ...[
            BookCard(
              book: b,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: b.id!))),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, color: scheme.primary, size: 28),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
