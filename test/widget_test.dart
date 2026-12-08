import 'dart:convert';
import 'dart:io';

import 'package:biblioteca_bjus/core/password_hasher.dart';
import 'package:biblioteca_bjus/core/validators.dart';
import 'package:biblioteca_bjus/models/book.dart';
import 'package:biblioteca_bjus/models/online_book.dart';
import 'package:biblioteca_bjus/services/open_library_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('Validaciones de usuario', () {
    test('correo valido e invalido', () {
      expect(Validators.email('admin@biblioteca.mx'), isNull);
      expect(Validators.email('sin-arroba'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('contrasena: longitud, letras y numeros', () {
      expect(Validators.password('Biblioteca123'), isNull);
      expect(Validators.password('corta1'), isNotNull);
      expect(Validators.password('soloLetrasAqui'), isNotNull);
      expect(Validators.password('1234567890'), isNotNull);
    });

    test('confirmacion de contrasena', () {
      expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
      expect(Validators.confirmPassword('otra12345', 'abc12345'), isNotNull);
    });
  });

  group('Validaciones de libro', () {
    test('campos obligatorios vacios', () {
      expect(Validators.bookTitle('  '), isNotNull);
      expect(Validators.author(''), isNotNull);
      expect(Validators.publisher(null), isNotNull);
      expect(Validators.classification(null), isNotNull);
      expect(Validators.editionDate(null), isNotNull);
    });

    test('autor con numeros se rechaza', () {
      expect(Validators.author('Juan 123'), isNotNull);
      expect(Validators.author('Juan Pérez'), isNull);
    });

    test('fecha futura se rechaza', () {
      expect(Validators.editionDate(DateTime.now().add(const Duration(days: 30))), isNotNull);
      expect(Validators.editionDate(DateTime(2020, 5, 1)), isNull);
    });
  });

  test('hash de contrasena: verifica la correcta y rechaza la incorrecta', () {
    final salt = PasswordHasher.newSalt();
    final h = PasswordHasher.hash('Biblioteca123', salt);
    expect(PasswordHasher.verify('Biblioteca123', salt, h), isTrue);
    expect(PasswordHasher.verify('biblioteca123', salt, h), isFalse);
    expect(h, isNot(contains('Biblioteca123')));
  });

  test('Book: toMap/fromMap conserva los datos', () {
    final b = Book(
      id: 7,
      title: 'Programación avanzada',
      author: 'Juan Pérez',
      publisher: 'Alfaomega',
      classification: 'Computación',
      editionDate: DateTime(2021, 3, 15),
    );
    final r = Book.fromMap(b.toMap());
    expect(r.id, 7);
    expect(r.title, b.title);
    expect(r.editionDate, b.editionDate);
  });

  group('API Open Library', () {
    const sample = {
      'docs': [
        {
          'title': 'Clean Code',
          'author_name': ['Robert C. Martin'],
          'publisher': ['Prentice Hall'],
          'first_publish_year': 2008,
          'subject': ['Computer software', 'Programming'],
        },
        {'title': 'Libro sin datos'},
      ]
    };

    test('procesa la respuesta JSON y completa campos ausentes', () async {
      final client = MockClient((req) async {
        expect(req.url.host, 'openlibrary.org');
        expect(req.url.queryParameters['q'], 'clean code');
        return http.Response(jsonEncode(sample), 200, headers: {'content-type': 'application/json'});
      });
      final list = await OpenLibraryService(client: client).search('clean code');
      expect(list, hasLength(2));
      expect(list[0].author, 'Robert C. Martin');
      expect(list[0].classification, 'Computación');
      expect(list[1].author, 'Autor desconocido');
      expect(list[1].classification, 'General');
    });

    test('respuesta vacia devuelve lista vacia', () async {
      final client = MockClient((_) async => http.Response('{"docs": []}', 200));
      expect(await OpenLibraryService(client: client).search('zzzz'), isEmpty);
    });

    test('sin conexion lanza ApiException con mensaje claro', () async {
      final client = MockClient((_) async => throw const SocketException('sin red'));
      expect(
        () => OpenLibraryService(client: client).search('algo'),
        throwsA(isA<ApiException>().having((e) => e.message, 'mensaje', contains('Sin conexión'))),
      );
    });

    test('error HTTP 500 y JSON invalido se manejan', () async {
      final c500 = MockClient((_) async => http.Response('error', 500));
      expect(() => OpenLibraryService(client: c500).search('x'), throwsA(isA<ApiException>()));
      final cBad = MockClient((_) async => http.Response('<html>', 200));
      expect(() => OpenLibraryService(client: cBad).search('x'), throwsA(isA<ApiException>()));
    });

    test('busqueda vacia no llama a la API', () {
      final client = MockClient((_) async => fail('no debe hacer la peticion'));
      expect(() => OpenLibraryService(client: client).search('  '), throwsA(isA<ApiException>()));
    });
  });

  test('clasificacion automatica por materias', () {
    expect(OnlineBook.classify(['Fantasy fiction']), 'Literatura');
    expect(OnlineBook.classify(['World War, 1939-1945']), 'Historia');
    expect(OnlineBook.classify([]), 'General');
  });
}
