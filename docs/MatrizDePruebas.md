# Matriz de pruebas — Biblioteca BJUS

Pruebas manuales ejecutadas el 08/12/2026 sobre la versión *release* (APK) instalada en el emulador Pixel 9 (Android 17, API 37.1).
Además se ejecutaron 14 pruebas automáticas con `flutter test` (todas aprobadas).

| No. | Funcionalidad | Acción realizada | Resultado esperado | Resultado obtenido | Estado | Evidencia |
|---|---|---|---|---|---|---|
| 1 | Inicio de sesión | Entrar con admin@biblioteca.mx / Biblioteca123 | Acceso permitido | Muestra el panel "Hola, Administrador" | Aprobada | 05_inicio.png |
| 2 | Inicio de sesión | Correo correcto con contraseña incorrecta | Mostrar mensaje de error | "Correo o contraseña incorrectos" | Aprobada | 04_login_error.png |
| 3 | Inicio de sesión | Pulsar Entrar con campos vacíos | Impedir el envío y marcar campos | "El correo es obligatorio" / "La contraseña es obligatoria" | Aprobada | 03_login_validacion.png |
| 4 | Registro | Nombre "Jo", correo "correo", contraseña "abc", confirmación distinta | Rechazar con mensajes por campo | 4 mensajes de error específicos | Aprobada | 28_registro_formatos_invalidos.png |
| 5 | Registro | Datos válidos (Alumno Demo, contraseña Alumno2026) | Crear cuenta y entrar | Cuenta creada, sesión iniciada | Aprobada | 29_registro_exitoso.png |
| 6 | Formulario de libro | Guardar con todos los campos vacíos | Impedir el envío | 5 errores + aviso "Corrige los campos marcados en rojo" | Aprobada | 08_formulario_validacion.png |
| 7 | Validaciones | Autor "Juan 123" | Rechazar la entrada | "El autor no debe contener números" | Aprobada | 09_validacion_autor.png |
| 8 | Almacenamiento | Guardar "Redes de computadoras" (Andrew Tanenbaum) | Confirmar almacenamiento | "Libro guardado correctamente" | Aprobada | 15_libro_guardado.png |
| 9 | Almacenamiento | Buscar "Tanenbaum" en el inventario | Mostrar el registro guardado | Aparece la tarjeta del libro | Aprobada | 16_busqueda_local.png |
| 10 | Actualización | Editar editorial de "Programación avanzada" | Mostrar datos actualizados | "Libro actualizado correctamente" y nueva editorial | Aprobada | 11b_…, 12_libro_actualizado.png |
| 11 | Eliminación | Deslizar tarjeta y confirmar | Eliminar tras confirmar | Diálogo de confirmación y mensaje "Libro eliminado" | Aprobada | 13_…, 14_libro_eliminado.png |
| 12 | Eliminación | Pulsar DESHACER | Restaurar el libro | El libro vuelve al listado | Aprobada | 14b_deshacer.png |
| 13 | Validaciones | Guardar un libro con título y autor ya existentes | Rechazar duplicado | "Ya existe un libro con ese título y autor" | Aprobada | 22_libro_duplicado.png |
| 14 | API | Buscar "clean code" en Open Library | Mostrar información recibida | Lista de libros con autor, editorial y año | Aprobada | 17_api_resultados.png |
| 15 | API | Modo avión y buscar | Mostrar mensaje de error | "Sin conexión a internet…" con botón Reintentar | Aprobada | 20_api_sin_conexion.png |
| 16 | API | Quitar modo avión y pulsar Reintentar | Recuperarse y mostrar resultados | Resultados de "don quijote" | Aprobada | 21_api_reintento_ok.png |
| 17 | API → Almacenamiento | Agregar un resultado de la API | Formulario precargado y guardado | Datos precargados; guardado correcto | Aprobada | 18_, 19_guardado_desde_api.png |
| 18 | Navegación | Cambiar entre Inicio, Libros, En línea y Perfil | Mostrar la sección correcta | Cada pestaña muestra su pantalla | Aprobada | 05, 06, 17a, 23 |
| 19 | Filtros | Seleccionar la clasificación "Computación" | Mostrar solo esa clasificación | Solo aparece "Programación avanzada" | Aprobada | 06b_filtro_clasificacion.png |
| 20 | Sesión | Cerrar la app y volver a abrirla | Conservar sesión y datos | Entra directo al panel con los 7 libros | Aprobada | 30_persistencia_tras_reinicio.png |
| 21 | Sesión | Cerrar sesión | Volver a bienvenida | Diálogo de confirmación y regreso a la pantalla inicial | Aprobada | 24_, 25a_bienvenida_tras_logout.png |

**Pruebas fallidas:** durante el desarrollo, la primera versión del ensayo de edición con `Ctrl+A` no reemplazó el texto del campo
(error de la herramienta de prueba, no de la app); se repitió borrando el texto y la prueba 10 quedó aprobada.

**No cubierto:** bloqueo temporal tras 5 contraseñas incorrectas (implementado en `AuthService.login`, sin evidencia en capturas).
