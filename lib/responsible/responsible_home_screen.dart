import 'package:flutter/material.dart';

import 'responsible_auth_screen.dart';
import 'responsible_data.dart';
import 'responsible_requests_screen.dart';
import 'responsible_settings_screen.dart';
import 'responsible_students_screen.dart';

class ResponsibleHomeScreen extends StatefulWidget {
  const ResponsibleHomeScreen({super.key, required this.data});
  final ResponsibleData data;
  @override
  State<ResponsibleHomeScreen> createState() => _ResponsibleHomeScreenState();
}

class _ResponsibleHomeScreenState extends State<ResponsibleHomeScreen> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      _Dashboard(
        data: widget.data,
        openStudents: () => setState(() => _index = 1),
        openRequests: () => setState(() => _index = 2),
      ),
      ResponsibleStudentsScreen(data: widget.data),
      ResponsibleRequestsScreen(data: widget.data),
      ResponsibleSettingsScreen(data: widget.data),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          ['Inicio', 'Prestadores', 'Solicitudes', 'Configuración'][_index],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout')
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(
                    builder: (_) => const ResponsibleAuthScreen(),
                  ),
                  (_) => false,
                );
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'logout', child: Text('Cerrar sesión')),
            ],
          ),
        ],
      ),
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Prestadores',
          ),
          NavigationDestination(
            icon: Icon(Icons.inbox_outlined),
            selectedIcon: Icon(Icons.inbox),
            label: 'Solicitudes',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Configuración',
          ),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.data,
    required this.openStudents,
    required this.openRequests,
  });
  final ResponsibleData data;
  final VoidCallback openStudents;
  final VoidCallback openRequests;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: data,
    builder: (context, _) => ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Hola, ${data.name.split(' ').first}',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          data.organization,
          style: const TextStyle(color: Color(0xFFAFC0D5)),
        ),
        Text(data.program, style: const TextStyle(color: Color(0xFFAFC0D5))),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Prestadores',
                value: '${data.students.length}',
                icon: Icons.groups_outlined,
                onTap: openStudents,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                label: 'Solicitudes',
                value:
                    '${data.requests.where((r) => r.status == 'Pendiente').length}',
                icon: Icons.inbox_outlined,
                onTap: openRequests,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _SummaryCard(
          label: 'Registros por revisar',
          value: '${data.pendingReviewCount}',
          icon: Icons.fact_check_outlined,
          onTap: openStudents,
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Mis prestadores',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
            TextButton(onPressed: openStudents, child: const Text('Ver todos')),
          ],
        ),
        ...data.students
            .take(3)
            .map(
              (student) =>
                  _StudentSummary(student: student, onTap: openStudents),
            ),
      ],
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xFF263B59),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFB8B5FF)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(label, style: const TextStyle(color: Color(0xFFAFC0D5))),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _StudentSummary extends StatelessWidget {
  const _StudentSummary({required this.student, required this.onTap});
  final ServiceStudent student;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final progress = (student.hours / student.goal).clamp(0.0, 1.0);
    return Card(
      color: const Color(0xFF263B59),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(child: Text(student.name.substring(0, 1))),
        title: Text(student.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${student.hours} h de ${student.goal} h · ${student.strict ? 'Estricta' : 'Flexible'}',
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 5),
            Text('${(progress * 100).round()}% · Servicio activo'),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        isThreeLine: true,
      ),
    );
  }
}
