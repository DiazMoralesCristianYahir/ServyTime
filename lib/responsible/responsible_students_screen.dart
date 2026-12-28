import 'package:flutter/material.dart';

import 'responsible_data.dart';
import 'responsible_vacations_screen.dart';

class ResponsibleStudentsScreen extends StatelessWidget {
  const ResponsibleStudentsScreen({super.key, required this.data});
  final ResponsibleData data;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: data,
    builder: (context, _) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Prestadores vinculados (${data.students.length})',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ...data.students.map(
          (s) => Card(
            color: const Color(0xFF263B59),
            child: ListTile(
              leading: CircleAvatar(child: Text(s.name.substring(0, 1))),
              title: Text(s.name),
              subtitle: Text(
                '${s.hours} h · ${s.strict ? 'Modalidad estricta' : 'Modalidad flexible'}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => StudentDetailScreen(data: data, student: s),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class StudentDetailScreen extends StatefulWidget {
  const StudentDetailScreen({
    super.key,
    required this.data,
    required this.student,
  });
  final ResponsibleData data;
  final ServiceStudent student;
  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  ServiceStudent get student => widget.student;
  Future<void> _changeMode() async {
    final newStrict = !student.strict;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar modalidad'),
        content: Text(
          'Cambiar de ${student.strict ? 'estricta' : 'flexible'} a ${newStrict ? 'estricta' : 'flexible'}? El cambio se aplicará ahora.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => student.strict = newStrict);
      widget.data.update();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Notificación de demostración: modalidad ${newStrict ? 'estricta' : 'flexible'} asignada a ${student.name}.',
          ),
        ),
      );
    }
  }

  Future<void> _editSchedule() async {
    final days = [...student.days];
    var entry = student.entry;
    var exit = student.exit;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Horario asignado'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...[
                  'Lunes',
                  'Martes',
                  'Miércoles',
                  'Jueves',
                  'Viernes',
                  'Sábado',
                  'Domingo',
                ].map(
                  (day) => CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(day),
                    value: days.contains(day),
                    onChanged: (value) => refresh(() {
                      value == true ? days.add(day) : days.remove(day);
                    }),
                  ),
                ),
                Row(
                  children: [
                    Expanded(child: Text('Entrada ${entry.format(context)}')),
                    TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: entry,
                        );
                        if (picked != null) refresh(() => entry = picked);
                      },
                      child: const Text('Cambiar'),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: Text('Salida ${exit.format(context)}')),
                    TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: exit,
                        );
                        if (picked != null) refresh(() => exit = picked);
                      },
                      child: const Text('Cambiar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      setState(() {
        student.days = days;
        student.entry = entry;
        student.exit = exit;
      });
      widget.data.update();
    }
  }

  Future<void> _correctRecord(AttendanceRecord record) async {
    final entry = TextEditingController(text: record.entry);
    final exit = TextEditingController(text: record.exit);
    final activity = TextEditingController(text: record.activity);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Corregir registro'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: entry,
              decoration: const InputDecoration(
                labelText: 'Hora de entrada (HH:MM)',
              ),
            ),
            TextField(
              controller: exit,
              decoration: const InputDecoration(
                labelText: 'Hora de salida (HH:MM)',
              ),
            ),
            TextField(
              controller: activity,
              decoration: const InputDecoration(labelText: 'Actividad'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Guardar corrección'),
          ),
        ],
      ),
    );
    if (confirmed == true &&
        entry.text.trim().isNotEmpty &&
        exit.text.trim().isNotEmpty &&
        activity.text.trim().isNotEmpty) {
      setState(() {
        record.entry = entry.text.trim();
        record.exit = exit.text.trim();
        record.activity = activity.text.trim();
      });
      widget.data.update();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Corrección demostrativa guardada.')),
        );
      }
    }
    entry.dispose();
    exit.dispose();
    activity.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.data,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Detalle del prestador')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            student.name,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          Text(
            student.school,
            style: const TextStyle(color: Color(0xFFAFC0D5)),
          ),
          const SizedBox(height: 16),
          _detail('Inicio del servicio', _date(student.startDate)),
          _detail('Estado', 'Activo'),
          _detail('Horas acumuladas', '${student.hours} de ${student.goal} h'),
          _detail('Modalidad', student.strict ? 'Estricta' : 'Flexible'),
          _detail(
            'Horario',
            '${student.days.join(', ')} · ${student.entry.format(context)}–${student.exit.format(context)}',
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _changeMode,
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Cambiar modalidad'),
          ),
          OutlinedButton.icon(
            onPressed: _editSchedule,
            icon: const Icon(Icons.schedule),
            label: const Text('Editar horario'),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ResponsibleVacationsScreen(
                  data: widget.data,
                  selectedStudent: student,
                ),
              ),
            ),
            icon: const Icon(Icons.beach_access_outlined),
            label: const Text('Vacaciones individuales'),
          ),
          const SizedBox(height: 18),
          const Text(
            'Historial de registros',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...student.records.map(
            (r) => Card(
              color: const Color(0xFF263B59),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _date(r.date),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Corregir',
                          onPressed: () => _correctRecord(r),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ],
                    ),
                    Text('${r.entry} – ${r.exit} · ${r.hours} h'),
                    Text(r.activity),
                    const Text(
                      'Completado',
                      style: TextStyle(color: Color(0xFF9ECAAE)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 145,
          child: Text(label, style: const TextStyle(color: Color(0xFFAFC0D5))),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
