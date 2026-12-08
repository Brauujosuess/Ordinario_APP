import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/online_book.dart';

/// Error al consumir la API, con mensaje claro para el usuario.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// Cliente de la API publica de Open Library.
///
/// Endpoint:  GET https://openlibrary.org/search.json
/// Parametros: q (texto), limit (maximo de resultados), fields (campos a regresar)
class OpenLibraryService {
  OpenLibraryService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _host = 'openlibrary.org';

  Future<List<OnlineBook>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) throw ApiException('Escribe un título, autor o tema para buscar');

    final uri = Uri.https(_host, '/search.json', {
      'q': q,
      'limit': '20',
      'fields': 'title,author_name,publisher,first_publish_year,subject',
    });

    try {
      final response = await _client.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        throw ApiException('El servicio respondió con error (${response.statusCode}). Intenta más tarde.');
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final docs = (data is Map<String, dynamic>) ? data['docs'] : null;
      if (docs is! List) throw ApiException('La respuesta del servicio no tiene el formato esperado');

      return docs.whereType<Map<String, dynamic>>().map(OnlineBook.fromJson).toList();
    } on ApiException {
      rethrow;
    } on SocketException {
      throw ApiException('Sin conexión a internet. Revisa tu red e intenta de nuevo.');
    } on TimeoutException {
      throw ApiException('El servicio tardó demasiado en responder. Intenta de nuevo.');
    } on http.ClientException {
      throw ApiException('No se pudo conectar con el servicio. Revisa tu conexión.');
    } on FormatException {
      throw ApiException('Los datos recibidos están dañados (JSON inválido).');
    }
  }
}
