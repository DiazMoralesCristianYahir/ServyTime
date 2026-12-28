import 'package:flutter/material.dart';

// Datos temporales compartidos durante la demostración del Responsable.
class ResponsibleData extends ChangeNotifier {
  String name = 'Carlos Hernández';
  String email = '';
  String organization = 'Centro de Servicio Social';
  String program = 'Apoyo Administrativo';
  String invitationCode = 'SERVY-8K42P';

  final List<ServiceStudent> students = [
    ServiceStudent(
      name: 'Ana López',
      school: 'Universidad Central',
      hours: 280,
      goal: 480,
      strict: true,
      startDate: DateTime(2026, 2, 2),
      days: ['Lunes', 'Miércoles', 'Viernes'],
    ),
    ServiceStudent(
      name: 'Luis Martínez',
      school: 'Instituto Metropolitano',
      hours: 190,
      goal: 480,
      strict: false,
      startDate: DateTime(2026, 3, 9),
      days: ['Martes', 'Jueves'],
    ),
    ServiceStudent(
      name: 'Sofía Ramírez',
      school: 'Universidad del Valle',
      hours: 410,
      goal: 480,
      strict: false,
      startDate: DateTime(2025, 11, 3),
      days: ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'],
    ),
  ];

  final List<LinkRequest> requests = [
    LinkRequest(
      'Mariana Torres',
      'Universidad del Norte',
      DateTime(2026, 12, 20),
    ),
    LinkRequest('Diego Flores', 'Instituto Central', DateTime(2026, 12, 22)),
  ];
  final List<VacationPeriod> generalVacations = [];
  final List<_DemoPendingDay> _pendingDays = [
    _DemoPendingDay('Ana López', DateTime(2026, 12, 23)),
    _DemoPendingDay('Luis Martínez', DateTime(2026, 12, 24)),
  ];

  int get pendingReviewCount => _pendingDays.where((pending) {
    final student = students.where((s) => s.name == pending.studentName);
    return student.isNotEmpty && !isVacationDay(student.first, pending.date);
  }).length;

  void update() => notifyListeners();

  // Una configuración individual reemplaza la general, incluso si está vacía.
  bool isVacationDay(ServiceStudent student, DateTime day) {
    final periods = student.individualVacationOverride
        ? student.individualVacations
        : generalVacations;
    return periods.any(
      (period) => !day.isBefore(period.start) && !day.isAfter(period.end),
    );
  }

  void generateCode() {
    final suffix = DateTime.now().millisecondsSinceEpoch.toString();
    invitationCode = 'SERVY-${suffix.substring(suffix.length - 5)}';
    notifyListeners();
  }
}

class ServiceStudent {
  ServiceStudent({
    required this.name,
    required this.school,
    required this.hours,
    required this.goal,
    required this.strict,
    required this.startDate,
    required this.days,
    this.entry = const TimeOfDay(hour: 9, minute: 0),
    this.exit = const TimeOfDay(hour: 13, minute: 0),
  });

  final String name;
  final String school;
  int hours;
  final int goal;
  bool strict;
  DateTime startDate;
  List<String> days;
  TimeOfDay entry;
  TimeOfDay exit;
  final List<AttendanceRecord> records = [
    AttendanceRecord(
      DateTime(2026, 12, 18),
      '09:00',
      '13:00',
      'Apoyo administrativo',
      4,
    ),
    AttendanceRecord(
      DateTime(2026, 12, 17),
      '09:05',
      '13:00',
      'Organización de archivos',
      4,
    ),
  ];
  List<VacationPeriod> individualVacations = [];
  bool individualVacationOverride = false;
}

class AttendanceRecord {
  AttendanceRecord(this.date, this.entry, this.exit, this.activity, this.hours);
  final DateTime date;
  String entry;
  String exit;
  String activity;
  int hours;
}

class LinkRequest {
  LinkRequest(this.name, this.school, this.date);
  final String name;
  final String school;
  final DateTime date;
  String status = 'Pendiente';
}

class VacationPeriod {
  VacationPeriod(this.start, this.end, this.label);
  final DateTime start;
  final DateTime end;
  final String label;
}

class _DemoPendingDay {
  _DemoPendingDay(this.studentName, this.date);
  final String studentName;
  final DateTime date;
}
