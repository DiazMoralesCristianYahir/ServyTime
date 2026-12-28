import 'package:flutter/material.dart';

import 'responsible_data.dart';

class ResponsibleRequestsScreen extends StatelessWidget {
  const ResponsibleRequestsScreen({super.key, required this.data});
  final ResponsibleData data;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: data,
    builder: (context, _) {
      final requests = data.requests
          .where((r) => r.status == 'Pendiente')
          .toList();
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Solicitudes de vinculación (${requests.length})',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          if (requests.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Text('No hay solicitudes pendientes.'),
            ),
          ...requests.map(
            (request) => Card(
              color: const Color(0xFF263B59),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                      ),
                    ),
                    Text(request.school),
                    Text('Solicitud: ${_date(request.date)}'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              request.status = 'Rechazada';
                              data.update();
                            },
                            child: const Text('Rechazar'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              data.students.add(
                                ServiceStudent(
                                  name: request.name,
                                  school: request.school,
                                  hours: 0,
                                  goal: 480,
                                  strict: true,
                                  startDate: DateTime.now(),
                                  days: ['Lunes', 'Miércoles', 'Viernes'],
                                ),
                              );
                              request.status = 'Aceptada';
                              data.update();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${request.name} se agregó a Mis prestadores.',
                                  ),
                                ),
                              );
                            },
                            child: const Text('Aceptar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}
