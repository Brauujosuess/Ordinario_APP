import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/constants.dart';
import '../core/ui_helpers.dart';
import '../core/validators.dart';
import '../models/book.dart';

/// Formulario para agregar un libro nuevo o editar uno existente.
/// Si recibe [book] con id, actualiza; si no, inserta. [book] sin id sirve
/// para precargar datos (por ejemplo, los obtenidos de Open Library).
class BookFormScreen extends StatefulWidget {
  const BookFormScreen({super.key, this.book});

  final Book? book;

  bool get isEditing => book?.id != null;

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _author;
  late final TextEditingController _publisher;
  String? _classification;
  DateTime? _date;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _title = TextEditingController(text: b?.title ?? '');
    _author = TextEditingController(text: b?.author ?? '');
    _publisher = TextEditingController(text: b?.publisher ?? '');
    _classification = b?.classification;
    _date = b?.editionDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _publisher.dispose();
    super.dispose();
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(1450),
      lastDate: now,
      helpText: 'Fecha de edición',
      locale: const Locale('es', 'MX'),
    );
    if (picked != null) {
      setState(() => _date = picked);
      field.didChange(picked);
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      UiHelpers.showSnack(context, 'Corrige los campos marcados en rojo', error: true);
      return;
    }
    setState(() => _saving = true);
    final scope = AppScope.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final id = widget.book?.id;
      if (await scope.books.exists(_title.text, _author.text, exceptId: id)) {
        if (mounted) UiHelpers.showSnack(context, 'Ya existe un libro con ese título y autor', error: true);
        return;
      }
      final book = Book(
        id: id,
        title: _title.text.trim(),
        author: _author.text.trim(),
        publisher: _publisher.text.trim(),
        classification: _classification!,
        editionDate: _date!,
      );
      if (widget.isEditing) {
        await scope.books.update(book);
      } else {
        await scope.books.insert(book);
      }
      scope.notifyBooksChanged();
      navigator.pop(true);
      // El aviso se muestra en la pantalla anterior, ya visible.
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(widget.isEditing ? 'Libro actualizado correctamente' : 'Libro guardado correctamente')),
        ]),
        backgroundColor: const Color(0xFF2E7D5B),
      ));
    } catch (_) {
      if (mounted) UiHelpers.showSnack(context, 'No se pudo guardar el libro. Intenta de nuevo.', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? 'Editar libro' : 'Agregar libro')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Título', hintText: 'Ej. Programación avanzada', prefixIcon: Icon(Icons.title_rounded)),
                  validator: Validators.bookTitle,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _author,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Autor', hintText: 'Ej. Juan Pérez', prefixIcon: Icon(Icons.person_outline_rounded)),
                  validator: Validators.author,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _publisher,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Editorial', prefixIcon: Icon(Icons.business_rounded)),
                  validator: Validators.publisher,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _classification,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Clasificación', prefixIcon: Icon(Icons.category_outlined)),
                  items: [
                    for (final c in AppConstants.classifications)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => setState(() => _classification = v),
                  validator: Validators.classification,
                ),
                const SizedBox(height: 16),
                FormField<DateTime>(
                  initialValue: _date,
                  validator: (_) => Validators.editionDate(_date),
                  builder: (field) => InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _pickDate(field),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Fecha de edición',
                        prefixIcon: const Icon(Icons.event_rounded),
                        suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
                        errorText: field.errorText,
                      ),
                      child: Text(
                        _date == null ? 'Selecciona una fecha' : UiHelpers.formatDate(_date!),
                        style: TextStyle(color: _date == null ? Colors.black45 : Colors.black87, fontSize: 16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : const Icon(Icons.save_rounded),
                  label: Text(widget.isEditing ? 'Guardar cambios' : 'Guardar libro'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                  child: const Text('Cancelar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
