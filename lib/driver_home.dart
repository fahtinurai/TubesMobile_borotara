import 'package:flutter/material.dart';
import 'models.dart';

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  int _selectedIndex = 0;
  late AppData _data;

  @override
  void initState() {
    super.initState();
    _data = AppData.instance;
  }

  void _onAddReport(DamageReport report) {
    setState(() {
      _data.addReport(report);
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = _data.vehicles;
    final reports = _data.reports;

    final pages = [
      DashboardPage(
        vehicles: vehicles,
        reports: reports,
        onAddReport: _onAddReport,
      ),
      VehiclesPage(vehicles: vehicles),
      ReportsPage(
        reports: reports,
        vehicles: vehicles,
        onAddReport: _onAddReport,
      ),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Bengkel'),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car),
            label: 'Kendaraan',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

/// DASHBOARD DRIVER

class DashboardPage extends StatelessWidget {
  final List<Vehicle> vehicles;
  final List<DamageReport> reports;
  final void Function(DamageReport) onAddReport;

  const DashboardPage({
    super.key,
    required this.vehicles,
    required this.reports,
    required this.onAddReport,
  });

  @override
  Widget build(BuildContext context) {
    final todayReports = reports
        .where((r) =>
            r.createdAt.year == DateTime.now().year &&
            r.createdAt.month == DateTime.now().month &&
            r.createdAt.day == DateTime.now().day)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Halo, Driver 👋',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Ringkasan hari ini:',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DashboardCard(
                  title: 'Kendaraan',
                  value: vehicles.length.toString(),
                  subtitle: 'yang diassign ke kamu',
                  icon: Icons.directions_car,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DashboardCard(
                  title: 'Laporan',
                  value: todayReports.length.toString(),
                  subtitle: 'dibuat hari ini',
                  icon: Icons.report_problem,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Laporan terbaru',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (reports.isEmpty)
            const Text('Belum ada laporan. Semoga armada sehat semua. 😄')
          else
            Column(
              children: reports.take(5).map((r) {
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.report),
                    title: Text(r.title),
                    subtitle: Text(
                      '${r.vehicle.name} • ${r.vehicle.plateNumber}\n'
                      '${r.severity} • ${_formatDateTime(r.createdAt)}',
                    ),
                    isThreeLine: true,
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 20),
          Center(
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Buat Laporan Kerusakan'),
              onPressed: () async {
                final result = await Navigator.push<DamageReport>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReportFormPage(
                      vehicles: vehicles,
                    ),
                  ),
                );
                if (result != null) {
                  onAddReport(result);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Laporan berhasil ditambahkan.'),
                      ),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}-'
        '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;

  const _DashboardCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// VEHICLES PAGE

class VehiclesPage extends StatelessWidget {
  final List<Vehicle> vehicles;

  const VehiclesPage({super.key, required this.vehicles});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vehicles.length,
      itemBuilder: (context, index) {
        final v = vehicles[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.directions_car),
            title: Text(v.name),
            subtitle: Text('${v.plateNumber} • ${v.status}'),
          ),
        );
      },
    );
  }
}

/// REPORTS PAGE

class ReportsPage extends StatelessWidget {
  final List<DamageReport> reports;
  final List<Vehicle> vehicles;
  final void Function(DamageReport) onAddReport;

  const ReportsPage({
    super.key,
    required this.reports,
    required this.vehicles,
    required this.onAddReport,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: reports.isEmpty
          ? const Center(
              child: Text('Belum ada laporan kerusakan.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final r = reports[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.report_gmailerrorred),
                    title: Text(r.title),
                    subtitle: Text(
                      '${r.vehicle.name} • ${r.vehicle.plateNumber}\n'
                      '${r.severity} • Status: ${r.status.label}',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<DamageReport>(
            context,
            MaterialPageRoute(
              builder: (_) => ReportFormPage(vehicles: vehicles),
            ),
          );
          if (result != null) {
            onAddReport(result);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Laporan berhasil ditambahkan.'),
                ),
              );
            }
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Laporan Baru'),
      ),
    );
  }
}

/// REPORT FORM PAGE

class ReportFormPage extends StatefulWidget {
  final List<Vehicle> vehicles;

  const ReportFormPage({super.key, required this.vehicles});

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final _formKey = GlobalKey<FormState>();
  Vehicle? _selectedVehicle;
  String _title = '';
  String _description = '';
  String _severity = 'Ringan';

  final List<String> _severityOptions = ['Ringan', 'Sedang', 'Berat'];

  @override
  void initState() {
    super.initState();
    if (widget.vehicles.isNotEmpty) {
      _selectedVehicle = widget.vehicles.first;
    }
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;

    if (_selectedVehicle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kendaraan terlebih dahulu.'),
        ),
      );
      return;
    }

    _formKey.currentState?.save();

    final report = DamageReport(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      vehicle: _selectedVehicle!,
      title: _title,
      description: _description,
      severity: _severity,
      createdAt: DateTime.now(),
      status: ReportStatus.pending,
    );

    Navigator.pop(context, report);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Kerusakan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<Vehicle>(
                value: _selectedVehicle,
                items: widget.vehicles
                    .map(
                      (v) => DropdownMenuItem(
                        value: v,
                        child: Text('${v.name} • ${v.plateNumber}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedVehicle = v;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Kendaraan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Judul Kerusakan',
                  hintText: 'Contoh: Rem belakang kurang pakem',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  return null;
                },
                onSaved: (value) {
                  _title = value!.trim();
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  hintText: 'Jelaskan kondisi kerusakan secara singkat...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Deskripsi tidak boleh kosong';
                  }
                  return null;
                },
                onSaved: (value) {
                  _description = value!.trim();
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _severity,
                items: _severityOptions
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _severity = value ?? 'Ringan';
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Tingkat Keparahan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: const Text('Kirim Laporan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// PROFILE PAGE

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 30,
                child: Icon(Icons.person, size: 32),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Driver Bengkel',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  const Text('ID: DRV-001'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Info Akun',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const ListTile(
            leading: Icon(Icons.phone),
            title: Text('Nomor Telepon'),
            subtitle: Text('0812-3456-7890'),
          ),
          const ListTile(
            leading: Icon(Icons.mail),
            title: Text('Email'),
            subtitle: Text('driver@example.com'),
          ),
          const Spacer(),
          Center(
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }
}
