import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/constants.dart';
import '../core/ui_helpers.dart';

/// Perfil del usuario con datos de la sesion, informacion de la app y cierre de sesion.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final user = scope.auth.currentUser;
    final scheme = Theme.of(context).colorScheme;
    final initial = (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : '?';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text('Perfil', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: scheme.primary,
                  child: Text(initial, style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(user?.email ?? '', style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text(AppConstants.appName),
                subtitle: Text('Versión 1.0.0 · Flutter + SQLite + Open Library API'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.storage_rounded),
                title: const Text('Almacenamiento'),
                subtitle: const Text('Los datos se guardan localmente en este dispositivo (SQLite).'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.security_rounded),
                title: const Text('Seguridad'),
                subtitle: const Text('Contraseñas protegidas con SHA-256 y sal aleatoria.'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: scheme.error,
            side: BorderSide(color: scheme.error),
          ),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Cerrar sesión'),
          onPressed: () async {
            final ok = await UiHelpers.confirm(
              context,
              title: 'Cerrar sesión',
              message: '¿Quieres salir de tu cuenta?',
              confirmText: 'Salir',
              danger: true,
            );
            if (ok) await scope.auth.logout();
          },
        ),
      ],
    );
  }
}
