import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'responsible_data.dart';
import 'responsible_vacations_screen.dart';

class ResponsibleSettingsScreen extends StatelessWidget {
  const ResponsibleSettingsScreen({super.key, required this.data});
  final ResponsibleData data;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: data,
    builder: (context, _) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Organización',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Card(
          color: const Color(0xFF263B59),
          child: ListTile(
            leading: const Icon(Icons.apartment_outlined),
            title: Text(data.organization),
            subtitle: Text(data.program),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Invitaciones',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        Card(
          color: const Color(0xFF263B59),
          child: ListTile(
            leading: const Icon(Icons.vpn_key_outlined),
            title: Text(data.invitationCode),
            subtitle: const Text('Código para solicitar vinculación'),
            trailing: IconButton(
              tooltip: 'Copiar',
              icon: const Icon(Icons.copy),
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: data.invitationCode),
                );
                if (context.mounted)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Código copiado.')),
                  );
              },
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: data.generateCode,
          icon: const Icon(Icons.refresh),
          label: const Text('Generar código de demostración'),
        ),
        const SizedBox(height: 18),
        const Text(
          'Administración',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        Card(
          color: const Color(0xFF263B59),
          child: ListTile(
            leading: const Icon(Icons.beach_access_outlined),
            title: const Text('Administrar vacaciones'),
            subtitle: Text(
              '${data.generalVacations.length} periodos generales',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ResponsibleVacationsScreen(data: data),
              ),
            ),
          ),
        ),
        Card(
          color: const Color(0xFF263B59),
          child: ListTile(
            leading: const Icon(Icons.groups_outlined),
            title: const Text('Horarios y modalidades'),
            subtitle: const Text('Configura cada prestador desde su detalle'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Abre Prestadores y selecciona una persona para editar su horario o modalidad.',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Cuenta',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        Card(
          color: const Color(0xFF263B59),
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(data.name),
            subtitle: Text(data.email),
          ),
        ),
      ],
    ),
  );
}
