import 'package:flutter/material.dart';

import 'responsible_data.dart';

class ResponsibleVacationsScreen extends StatefulWidget {
  const ResponsibleVacationsScreen({
    super.key,
    required this.data,
    this.selectedStudent,
  });
  final ResponsibleData data;
  final ServiceStudent? selectedStudent;
  @override
  State<ResponsibleVacationsScreen> createState() =>
      _ResponsibleVacationsScreenState();
}

class _ResponsibleVacationsScreenState
    extends State<ResponsibleVacationsScreen> {
  ServiceStudent? _student;
  @override
  void initState() {
    super.initState();
    _student = widget.selectedStudent;
  }

  Future<DateTime?> _pick(DateTime initial) => showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040),
  );

  Future<void> _addPeriod() async {
    final start = await _pick(DateTime.now());
    if (start == null || !mounted) return;
    final end = await _pick(start);
    if (end == null || !mounted) return;
    if (end.isBefore(start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La fecha final debe ser posterior a la inicial.'),
        ),
      );
      return;
    }
    final label = _student?.name ?? 'General';
    final period = VacationPeriod(start, end, label);
    setState(() {
      if (_student == null) {
        widget.data.generalVacations.add(period);
      } else {
        _student!.individualVacationOverride = true;
        _student!.individualVacations.add(period);
      }
    });
    widget.data.update();
  }

  @override
  Widget build(BuildContext context) {
    final periods = _student == null
        ? widget.data.generalVacations
        : _student!.individualVacations;
    return Scaffold(
      appBar: AppBar(title: const Text('Administrar vacaciones')),
      body: AnimatedBuilder(
        animation: widget.data,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Los periodos individuales tienen prioridad sobre los generales. Cambiar los periodos generales no borra excepciones.',
              style: TextStyle(color: Color(0xFFAFC0D5)),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ServiceStudent?>(
              initialValue: _student,
              decoration: const InputDecoration(
                labelText: 'Aplicar a',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<ServiceStudent?>(
                  value: null,
                  child: Text('Todos (general)'),
                ),
                ...widget.data.students.map(
                  (s) => DropdownMenuItem<ServiceStudent?>(
                    value: s,
                    child: Text(s.name),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _student = value),
            ),
            if (_student != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Usar configuración individual'),
                subtitle: Text(
                  _student!.individualVacationOverride
                      ? 'Reemplaza las vacaciones generales para esta persona.'
                      : 'Esta persona hereda las vacaciones generales.',
                ),
                value: _student!.individualVacationOverride,
                onChanged: (value) {
                  setState(() => _student!.individualVacationOverride = value);
                  widget.data.update();
                },
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _addPeriod,
              icon: const Icon(Icons.add),
              label: const Text('Agregar periodo'),
            ),
            const SizedBox(height: 18),
            Text(
              _student == null
                  ? 'Periodos generales'
                  : 'Periodos de ${_student!.name}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            if (periods.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'No hay periodos registrados.',
                  style: TextStyle(color: Color(0xFFAFC0D5)),
                ),
              ),
            ...periods.map(
              (period) => Card(
                color: const Color(0xFF263B59),
                child: ListTile(
                  leading: const Icon(Icons.beach_access_outlined),
                  title: Text('${_date(period.start)} – ${_date(period.end)}'),
                  subtitle: Text(period.label),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      setState(() => periods.remove(period));
                      widget.data.update();
                    },
                  ),
                ),
              ),
            ),
            if (_student != null && !_student!.individualVacationOverride) ...[
              const SizedBox(height: 20),
              const Text(
                'Vacaciones generales vigentes',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              ...widget.data.generalVacations.map(
                (p) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.public),
                  title: Text('${_date(p.start)} – ${_date(p.end)}'),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Los días de vacaciones no generan pendientes de registro. El historial de horas se conserva.',
              style: TextStyle(color: Color(0xFFAFC0D5)),
            ),
          ],
        ),
      ),
    );
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}
