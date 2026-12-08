import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/ui_helpers.dart';
import '../models/book.dart';
import '../models/online_book.dart';
import '../services/open_library_service.dart';
import '../widgets/state_views.dart';
import 'book_form_screen.dart';

enum _Status { idle, loading, success, empty, error }

/// Consume la API REST de Open Library: busca libros por titulo/autor/tema y
/// permite precargar el formulario de alta con los datos recibidos.
class OnlineSearchTab extends StatefulWidget {
  const OnlineSearchTab({super.key});

  @override
  State<OnlineSearchTab> createState() => _OnlineSearchTabState();
}

class _OnlineSearchTabState extends State<OnlineSearchTab> {
  final _ctrl = TextEditingController();
  _Status _status = _Status.idle;
  List<OnlineBook> _results = [];
  String _errorMsg = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    FocusScope.of(context).unfocus();
    final api = AppScope.of(context).api;
    setState(() => _status = _Status.loading);
    try {
      final list = await api.search(_ctrl.text);
      if (!mounted) return;
      setState(() {
        _results = list;
        _status = list.isEmpty ? _Status.empty : _Status.success;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = e.message;
        _status = _Status.error;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMsg = 'Ocurrió un error inesperado.';
        _status = _Status.error;
      });
    }
  }

  void _addToInventory(OnlineBook o) {
    final prefill = Book(
      title: o.title,
      author: o.author,
      publisher: o.publisher,
      classification: o.classification,
      editionDate: o.editionDate,
    );
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookFormScreen(book: prefill)));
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
              Text('Buscar en línea', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Consulta la API de Open Library y agrega libros con un toque.', style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 12),
              TextField(
                controller: _ctrl,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  hintText: 'Título, autor o tema',
                  prefixIcon: const Icon(Icons.travel_explore_rounded),
                  suffixIcon: IconButton(
                    tooltip: 'Buscar',
                    icon: const Icon(Icons.arrow_forward_rounded),
                    onPressed: _search,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _body()),
      ],
    );
  }

  Widget _body() {
    switch (_status) {
      case _Status.idle:
        return const StateView(
          icon: Icons.public_rounded,
          title: 'Encuentra libros en internet',
          message: 'Escribe un título o autor, por ejemplo "Don Quijote" o "Gabriel García Márquez".',
        );
      case _Status.loading:
        return const Center(child: CircularProgressIndicator());
      case _Status.empty:
        return const StateView(
          icon: Icons.search_off_rounded,
          title: 'Sin resultados',
          message: 'La API no encontró libros con ese texto. Prueba con otra búsqueda.',
        );
      case _Status.error:
        return StateView(
          icon: Icons.wifi_off_rounded,
          title: 'No se pudo completar la búsqueda',
          message: _errorMsg,
          actionLabel: 'Reintentar',
          onAction: _search,
          isError: true,
        );
      case _Status.success:
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: _results.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final o = _results[i];
            final color = UiHelpers.classificationColor(o.classification);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                      child: Icon(UiHelpers.classificationIcon(o.classification), color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          Text(o.author, maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text('${o.publisher}${o.year != null ? ' · ${o.year}' : ''}',
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: Colors.black54)),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Agregar al inventario',
                      icon: const Icon(Icons.add_rounded),
                      onPressed: () => _addToInventory(o),
                    ),
                  ],
                ),
              ),
            );
          },
        );
    }
  }
}
