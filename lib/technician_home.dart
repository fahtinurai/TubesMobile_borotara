import 'package:flutter/material.dart';
import 'models.dart';

class TechnicianHomePage extends StatefulWidget {
  const TechnicianHomePage({super.key});

  @override
  State<TechnicianHomePage> createState() => _TechnicianHomePageState();
}

class _TechnicianHomePageState extends State<TechnicianHomePage> {
  int _selectedIndex = 0;
  late AppData _data;

  @override
  void initState() {
    super.initState();
    _data = AppData.instance;
  }

  void _onTabChange(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final reports = _data.reports;
    final pages = [
      TechnicianDashboard(reports: reports, onRefresh: _refresh),
      TechnicianTasksPage(onRefresh: _refresh),
      TechnicianHistoryPage(onRefresh: _refresh),
      const TechnicianProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teknisi Bengkel'),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabChange,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history_toggle_off),
            label: 'Riwayat',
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

/// DASHBOARD TEKNISI

class TechnicianDashboard extends StatelessWidget {
  final List<DamageReport> reports;
  final VoidCallback onRefresh;

  const TechnicianDashboard({
    super.key,
    required this.reports,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final pending = reports.where((r) => r.status == ReportStatus.pending).length;
    final inProgress =
        reports.where((r) => r.status == ReportStatus.inProgress).length;
    final waitingPart =
        reports.where((r) => r.status == ReportStatus.waitingPart).length;
    final done = reports.where((r) => r.status == ReportStatus.done).length;

    final todayTasks = reports
        .where((r) =>
            r.createdAt.year == DateTime.now().year &&
            r.createdAt.month == DateTime.now().month &&
            r.createdAt.day == DateTime.now().day)
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Halo, Teknisi 👨‍🔧',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Ringkasan tugas hari ini:',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatusCard(
                title: 'Laporan Baru',
                value: pending.toString(),
                color: Colors.orange,
              ),
              _StatusCard(
                title: 'Sedang dikerjakan',
                value: inProgress.toString(),
                color: Colors.blue,
              ),
              _StatusCard(
                title: 'Menunggu Part',
                value: waitingPart.toString(),
                color: Colors.purple,
              ),
              _StatusCard(
                title: 'Selesai',
                value: done.toString(),
                color: Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Tugas masuk hari ini: $todayTasks',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (reports.isEmpty)
            const Text('Belum ada laporan. Nikmati dulu teh hangatnya. 😄')
          else
            Column(
              children: reports
                  .take(5)
                  .map((r) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.directions_car),
                          title: Text(r.title),
                          subtitle: Text(
                              '${r.vehicle.name} • ${r.vehicle.plateNumber}\nStatus: ${r.status.label}'),
                          isThreeLine: true,
                        ),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatusCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// TUGAS TEKNISI

class TechnicianTasksPage extends StatefulWidget {
  final VoidCallback onRefresh;

  const TechnicianTasksPage({super.key, required this.onRefresh});

  @override
  State<TechnicianTasksPage> createState() => _TechnicianTasksPageState();
}

class _TechnicianTasksPageState extends State<TechnicianTasksPage> {
  late AppData _data;

  @override
  void initState() {
    super.initState();
    _data = AppData.instance;
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _data.pendingOrInProgress;

    if (tasks.isEmpty) {
      return const Center(
        child: Text('Belum ada tugas aktif.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final r = tasks[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.assignment),
            title: Text(r.title),
            subtitle: Text(
              '${r.vehicle.name} • ${r.vehicle.plateNumber}\n'
              'Severity: ${r.severity} • Status: ${r.status.label}',
            ),
            isThreeLine: true,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TechnicianReportDetailPage(report: r),
                ),
              );
              if (mounted) {
                setState(() {});
                widget.onRefresh();
              }
            },
          ),
        );
      },
    );
  }
}

/// DETAIL LAPORAN TEKNISI

class TechnicianReportDetailPage extends StatefulWidget {
  final DamageReport report;

  const TechnicianReportDetailPage({super.key, required this.report});

  @override
  State<TechnicianReportDetailPage> createState() =>
      _TechnicianReportDetailPageState();
}

class _TechnicianReportDetailPageState
    extends State<TechnicianReportDetailPage> {
  final _formKey = GlobalKey<FormState>();
  late ReportStatus _status;
  late TextEditingController _noteC;
  late TextEditingController _techNameC;

  @override
  void initState() {
    super.initState();
    _status = widget.report.status;
    _noteC = TextEditingController(text: widget.report.technicianNote ?? '');
    _techNameC =
        TextEditingController(text: widget.report.technicianName ?? 'Teknisi A');
  }

  @override
  void dispose() {
    _noteC.dispose();
    _techNameC.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      widget.report.status = _status;
      widget.report.technicianNote = _noteC.text.trim();
      widget.report.technicianName = _techNameC.text.trim();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perubahan tersimpan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.report;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                r.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${r.vehicle.name} • ${r.vehicle.plateNumber}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Severity: ${r.severity}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Keluhan driver:',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(r.description),
              const SizedBox(height: 16),
              DropdownButtonFormField<ReportStatus>(
                value: _status,
                items: ReportStatus.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _status = value ?? ReportStatus.pending;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Status Pengerjaan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _techNameC,
                decoration: const InputDecoration(
                  labelText: 'Nama Teknisi',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Nama teknisi tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteC,
                decoration: const InputDecoration(
                  labelText: 'Catatan / Tindakan Perbaikan',
                  hintText:
                      'Contoh: Ganti kampas rem belakang dan bleeding minyak rem.',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _save,
                child: const Text('Simpan Perubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// RIWAYAT TUGAS

class TechnicianHistoryPage extends StatefulWidget {
  final VoidCallback onRefresh;

  const TechnicianHistoryPage({super.key, required this.onRefresh});

  @override
  State<TechnicianHistoryPage> createState() => _TechnicianHistoryPageState();
}

class _TechnicianHistoryPageState extends State<TechnicianHistoryPage> {
  late AppData _data;

  @override
  void initState() {
    super.initState();
    _data = AppData.instance;
  }

  @override
  Widget build(BuildContext context) {
    final history = _data.doneReports;

    if (history.isEmpty) {
      return const Center(
        child: Text('Belum ada tugas yang selesai.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final r = history[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.green),
            title: Text(r.title),
            subtitle: Text(
              '${r.vehicle.name} • ${r.vehicle.plateNumber}\n'
              'Teknisi: ${r.technicianName ?? '-'}',
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}

/// PROFIL TEKNISI

class TechnicianProfilePage extends StatelessWidget {
  const TechnicianProfilePage({super.key});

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
                child: Icon(Icons.engineering, size: 32),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Teknisi Bengkel',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  const Text('ID: TECH-001'),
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
            subtitle: Text('0821-0000-1234'),
          ),
          const ListTile(
            leading: Icon(Icons.mail),
            title: Text('Email'),
            subtitle: Text('teknisi@example.com'),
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
