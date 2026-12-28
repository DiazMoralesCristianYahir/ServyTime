import 'package:flutter/material.dart';

import '../responsible/responsible_auth_screen.dart';

const Color _accentColor = Color(0xFF4F46E5);

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Bienvenido a ServyTime',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Selecciona cómo deseas utilizar la aplicación.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFAFC0D5), fontSize: 15),
                  ),
                  const SizedBox(height: 34),
                  _RoleCard(
                    icon: Icons.manage_accounts_outlined,
                    title: 'Soy responsable',
                    description: 'Administra y supervisa el servicio social de tus prestadores.',
                    onTap: () => _openRoleAccess(context, 'Responsable'),
                  ),
                  const SizedBox(height: 16),
                  _RoleCard(
                    icon: Icons.school_outlined,
                    title: 'Soy prestador',
                    description: 'Registra tus actividades y consulta el avance de tu servicio.',
                    onTap: () => _openRoleAccess(context, 'Prestador'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // En esta etapa solo se confirma el rol; el acceso se construirá después.
  void _openRoleAccess(BuildContext context, String role) {
    if (role == 'Responsable') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ResponsibleAuthScreen()),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _RoleAccessPlaceholder(role: role),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF263B59),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: _accentColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: const Color(0xFFB8B5FF), size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFFAFC0D5),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Color(0xFFAFC0D5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleAccessPlaceholder extends StatelessWidget {
  const _RoleAccessPlaceholder({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Acceso $role')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'La pantalla de acceso para $role se agregará en la siguiente etapa.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFAFC0D5), fontSize: 16),
          ),
        ),
      ),
    );
  }
}
