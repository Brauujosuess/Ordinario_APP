import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Utilidades de interfaz compartidas por varias pantallas.
class UiHelpers {
  static final DateFormat _dateFmt = DateFormat("d 'de' MMMM 'de' y", 'es_MX');

  static String formatDate(DateTime d) => _dateFmt.format(d);

  /// Color e icono asociados a cada clasificacion (consistencia visual).
  static Color classificationColor(String c) {
    switch (c) {
      case 'Computación':
        return const Color(0xFF3F6FD8);
      case 'Matemáticas':
        return const Color(0xFF7E57C2);
      case 'Ciencias naturales':
        return const Color(0xFF2E9E6B);
      case 'Ciencias sociales':
        return const Color(0xFFE07A3E);
      case 'Literatura':
        return const Color(0xFFD64F6E);
      case 'Historia':
        return const Color(0xFF8D6E4A);
      case 'Arte y diseño':
        return const Color(0xFFD9A31E);
      case 'Filosofía':
        return const Color(0xFF4A8FA8);
      case 'Negocios':
        return const Color(0xFF546E7A);
      default:
        return const Color(0xFF6B7A99);
    }
  }

  static IconData classificationIcon(String c) {
    switch (c) {
      case 'Computación':
        return Icons.computer_rounded;
      case 'Matemáticas':
        return Icons.functions_rounded;
      case 'Ciencias naturales':
        return Icons.science_rounded;
      case 'Ciencias sociales':
        return Icons.groups_rounded;
      case 'Literatura':
        return Icons.auto_stories_rounded;
      case 'Historia':
        return Icons.account_balance_rounded;
      case 'Arte y diseño':
        return Icons.palette_rounded;
      case 'Filosofía':
        return Icons.psychology_rounded;
      case 'Negocios':
        return Icons.business_center_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  static void showSnack(BuildContext context, String message, {bool error = false, SnackBarAction? action}) {
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(children: [
          Icon(error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ]),
        backgroundColor: error ? scheme.error : const Color(0xFF2E7D5B),
        action: action,
      ));
  }

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Aceptar',
    bool danger = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(100, 44),
              backgroundColor: danger ? Theme.of(ctx).colorScheme.error : null,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
