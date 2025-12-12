import 'package:flutter/material.dart';

/// Status laporan untuk alur Driver ↔ Teknisi
enum ReportStatus { pending, inProgress, waitingPart, done }

extension ReportStatusLabel on ReportStatus {
  String get label {
    switch (this) {
      case ReportStatus.pending:
        return 'Menunggu';
      case ReportStatus.inProgress:
        return 'Sedang dikerjakan';
      case ReportStatus.waitingPart:
        return 'Menunggu sparepart';
      case ReportStatus.done:
        return 'Selesai';
    }
  }
}

class Vehicle {
  final String id;
  final String name;
  final String plateNumber;
  final String status;

  Vehicle({
    required this.id,
    required this.name,
    required this.plateNumber,
    required this.status,
  });
}

class DamageReport {
  final String id;
  final Vehicle vehicle;
  final String title;
  final String description;
  final String severity;
  ReportStatus status;
  String? technicianNote;
  String? technicianName;
  final DateTime createdAt;

  DamageReport({
    required this.id,
    required this.vehicle,
    required this.title,
    required this.description,
    required this.severity,
    required this.createdAt,
    this.status = ReportStatus.pending,
    this.technicianNote,
    this.technicianName,
  });
}

/// Data dummy bersama untuk Driver & Teknisi (in-memory)
class AppData {
  AppData._internal() {
    _initDummy();
  }

  static final AppData instance = AppData._internal();

  late List<Vehicle> vehicles;
  late List<DamageReport> reports;

  void _initDummy() {
    vehicles = [
      Vehicle(
        id: 'v1',
        name: 'Avanza Putih',
        plateNumber: 'N 1234 AB',
        status: 'Aktif',
      ),
      Vehicle(
        id: 'v2',
        name: 'Elf Box',
        plateNumber: 'L 9876 CD',
        status: 'Butuh Service',
      ),
      Vehicle(
        id: 'v3',
        name: 'Truk Kuning',
        plateNumber: 'M 4567 EF',
        status: 'Dalam Perbaikan',
      ),
    ];

    reports = [
      DamageReport(
        id: 'r1',
        vehicle: vehicles[1],
        title: 'Rem Kurang Pakem',
        description: 'Rem belakang terasa dalam dan kurang pakem saat turunan.',
        severity: 'Sedang',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        status: ReportStatus.pending,
      ),
      DamageReport(
        id: 'r2',
        vehicle: vehicles[2],
        title: 'Bocor Oli',
        description: 'Tetes oli di bawah mesin setelah kendaraan diparkir.',
        severity: 'Berat',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        status: ReportStatus.inProgress,
        technicianName: 'Teknisi A',
        technicianNote: 'Diduga dari seal cover, sedang dicek.',
      ),
    ];
  }

  void addReport(DamageReport report) {
    reports.insert(0, report);
  }

  List<DamageReport> get pendingOrInProgress => reports
      .where((r) =>
          r.status == ReportStatus.pending ||
          r.status == ReportStatus.inProgress ||
          r.status == ReportStatus.waitingPart)
      .toList();

  List<DamageReport> get doneReports =>
      reports.where((r) => r.status == ReportStatus.done).toList();
}
