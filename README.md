# Biblioteca BJUS

App móvil multiplataforma (Flutter/Dart) para **registrar y controlar el inventario de libros de una biblioteca**:
acceso con inicio de sesión/registro, listado, alta, edición y eliminación de libros, y consulta de datos en línea
mediante la API pública de Open Library.

> Proyecto del segundo instrumento (ordinario). Autor: Braulio Josue Urzua Santos · Matrícula 20206962.

## Funcionalidades

| Requisito del instrumento | Implementación |
|---|---|
| Acceso controlado | Registro e inicio de sesión (`AuthService`), contraseñas con SHA-256 + sal aleatoria, sesión persistente y bloqueo de 30 s tras 5 intentos fallidos |
| Validaciones | `lib/core/validators.dart` (correo, contraseña, autor sin números, fecha no futura, campos obligatorios, título+autor duplicados) |
| Navegación | `NavigationBar` con 4 módulos (Inicio, Libros, En línea, Perfil) + pantallas de detalle y formulario |
| CRUD de libros | Título, autor, editorial, clasificación y fecha de edición; agregar, editar, eliminar (con confirmación y *Deshacer*) |
| Consumo de API | `GET https://openlibrary.org/search.json` (`lib/services/open_library_service.dart`) |
| Persistencia | SQLite local con `sqflite` (tablas `users` y `books`) |
| Manejo de errores | Sin conexión, tiempo agotado, HTTP ≠ 200, JSON inválido, respuesta vacía, errores de base de datos |
| UI/UX | Material 3, tarjetas, colores por clasificación, estados vacíos/error con reintento, snackbars de confirmación |
| Pruebas | 14 pruebas automáticas (`flutter test`) + matriz de pruebas manuales en `docs/MatrizDePruebas.md` |

## Datos de acceso de prueba

- **Correo:** `admin@biblioteca.mx`
- **Contraseña:** `Biblioteca123`

(La cuenta y 5 libros de ejemplo se crean automáticamente la primera vez que se abre la app. También puedes registrar una cuenta nueva.)

## Requisitos

- Flutter 3.47 o superior (Dart ^3.13)
- Android SDK (API 24+) y un emulador o teléfono Android
- Conexión a internet solo para el módulo **En línea** (el resto funciona sin conexión)

## Instalación y ejecución

```bash
flutter pub get
flutter run                 # emulador o teléfono con depuración USB
flutter test                # pruebas automáticas
flutter build apk --release # genera build/app/outputs/flutter-apk/app-release.apk
```

### Instalar el APK en un teléfono Android

1. Copia `BibliotecaBJUS.apk` al teléfono (cable USB, Drive, WhatsApp, correo…).
2. Ábrelo desde el administrador de archivos. Si Android lo pide, permite *Instalar apps desconocidas* para esa app.
3. Abre **Biblioteca BJUS** e inicia sesión con la cuenta de prueba.

Por USB también se puede instalar con `adb install -r BibliotecaBJUS.apk`.

## Estructura del proyecto

```
lib/
├── main.dart                  # arranque, tema, localización y _AuthGate (sesión)
├── app_scope.dart             # inyección simple de servicios/repositorios
├── core/                      # constantes, tema, validadores, hash de contraseñas, utilidades de UI
├── models/                    # Book, AppUser, OnlineBook (JSON de la API)
├── data/                      # DatabaseHelper (SQLite) y repositorios CRUD
├── services/                  # AuthService y OpenLibraryService (HTTP)
├── screens/                   # welcome, login, register, home_shell, dashboard, books, form, detail, online, profile
└── widgets/                   # BookCard, StateView
test/widget_test.dart          # pruebas de validaciones, hash, modelo y API (con cliente HTTP simulado)
```

## Modelo de datos (SQLite `biblioteca.db`)

```sql
users(id INTEGER PK AUTOINCREMENT, name TEXT, email TEXT UNIQUE, password_hash TEXT, salt TEXT)
books(id INTEGER PK AUTOINCREMENT, title TEXT, author TEXT, publisher TEXT, classification TEXT, edition_date TEXT /* ISO-8601 */)
```

## API consumida

`GET https://openlibrary.org/search.json?q=<texto>&limit=20&fields=title,author_name,publisher,first_publish_year,subject`

Respuesta (resumen): `{ "docs": [ { "title": "...", "author_name": ["..."], "publisher": ["..."], "first_publish_year": 2008, "subject": ["..."] } ] }`.
`OnlineBook.fromJson` completa los campos ausentes y asigna una clasificación según las materias (`subject`).
