import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' show ClientException;
import 'package:url_launcher/url_launcher.dart';

import 'models/laporan.dart';
import 'models/sensor.dart';
import 'config/api_config.dart';
import 'pages/profile_page.dart';
import 'cubits/app_cubit.dart';
import 'widgets/sensor_card.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    BlocProvider(
      create: (_) => AppCubit()..init(),
      child: const AgriSenseApp(),
    ),
  );
}

class AgriSenseApp extends StatelessWidget {
  const AgriSenseApp({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<AppCubit, AppState>(
    builder: (context, state) {
      final app = context.read<AppCubit>();
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AgriSense',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF187A55),
            surface: const Color(0xFFF5F8F3),
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F8F3),
          cardTheme: CardThemeData(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF62C796),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF111A16),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        themeMode: app.darkMode ? ThemeMode.dark : ThemeMode.light,
        home: !app.initialized
            ? const _LaunchSplash()
            : app.user == null
            ? const LoginPage()
            : const HomePage(),
      );
    },
  );
}

void message(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      backgroundColor: error ? Colors.red : Colors.green,
    ),
  );
}

String friendlyError(Object error) {
  if (error is TimeoutException) {
    return 'Server API tidak merespons dalam 10 detik. Pastikan server aktif dan perangkat terhubung ke jaringan yang sama.';
  }
  if (error is ClientException) {
    return 'Koneksi ke API gagal. Periksa IP dan Wi-Fi; di browser, periksa CORS jika endpoint dapat dibuka langsung.';
  }
  return error.toString().replaceFirst('Exception: ', '');
}

Future<void> refreshWithFeedback(BuildContext context, AppCubit app) async {
  await app.refresh();
  if (context.mounted && app.lastApiError != null) {
    message(context, app.lastApiError!, error: true);
  }
}

class _LaunchSplash extends StatelessWidget {
  const _LaunchSplash();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E4938), Color(0xFF176D50), Color(0xFF25845E)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: -110,
            right: -100,
            child: _SplashOrb(size: 310),
          ),
          const Positioned(
            bottom: -140,
            left: -110,
            child: _SplashOrb(size: 350),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 34,
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 850),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: child,
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 390),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 118,
                          height: 118,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6FFF1),
                            borderRadius: BorderRadius.circular(36),
                            border: Border.all(color: Colors.white70, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF062B21)
                                    .withValues(alpha: .3),
                                blurRadius: 34,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.agriculture,
                            size: 68,
                            color: Color(0xFF145A43),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Text(
                          'AGRISENSE',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.2,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Monitoring Sensor Pertanian\nKabupaten Bandung',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: .88),
                                height: 1.45,
                              ),
                        ),
                        const SizedBox(height: 42),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: const SizedBox(
                            width: 190,
                            height: 4,
                            child: LinearProgressIndicator(
                              backgroundColor: Color(0x6675B99A),
                              color: Color(0xFFB9F5D2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'MENYIAPKAN DATA LAHAN',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: .78),
                                letterSpacing: 1.8,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SplashOrb extends StatelessWidget {
  final double size;

  const _SplashOrb({required this.size});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: Colors.white.withValues(alpha: .12),
        width: 1.5,
      ),
      color: Colors.white.withValues(alpha: .035),
    ),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController(), password = TextEditingController();
  bool registerMode = false, busy = false;
  final name = TextEditingController(), confirmation = TextEditingController();
  Future<void> submit() async {
    setState(() => busy = true);
    try {
      final app = context.read<AppCubit>();
      if (registerMode) {
        await app.register(
          name.text,
          email.text,
          password.text,
          confirmation.text,
        );
        if (mounted) {
          message(
            context,
            'Pendaftaran berhasil (HTTP ${app.lastActionStatusCode ?? 201}). Silakan login.',
          );
          setState(() => registerMode = false);
        }
      } else {
        await app.login(email.text, password.text);
        if (mounted && app.token.isNotEmpty)
          message(
            context,
            'Login berhasil (HTTP ${app.lastActionStatusCode ?? 200}).',
          );
      }
    } catch (e) {
      if (mounted) message(context, friendlyError(e), error: true);
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 34,
                child: Icon(Icons.agriculture, size: 36),
              ),
              const SizedBox(height: 12),
              const Text(
                'AgriSense',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const Text('Monitoring Sensor Pertanian Kabupaten Bandung'),
              const SizedBox(height: 24),
              if (registerMode) field(name, 'Nama', Icons.person),
              field(email, 'Email', Icons.email),
              field(password, 'Password', Icons.lock, secret: true),
              if (registerMode)
                field(
                  confirmation,
                  'Konfirmasi password',
                  Icons.lock_outline,
                  secret: true,
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: busy ? null : submit,
                  child: busy
                      ? const CircularProgressIndicator()
                      : Text(registerMode ? 'Daftar' : 'Masuk'),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => registerMode = !registerMode),
                child: Text(
                  registerMode
                      ? 'Sudah punya akun? Masuk'
                      : 'Belum punya akun? Daftar',
                ),
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('ATAU LIHAT DEMO'),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () => context.read<AppCubit>().enterPreview(
                              admin: true,
                            ),
                      icon: const Icon(Icons.admin_panel_settings_outlined),
                      label: const Text('Demo Admin'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () => context.read<AppCubit>().enterPreview(
                              admin: false,
                            ),
                      icon: const Icon(Icons.person_outline),
                      label: const Text('Demo Petani'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Data contoh lokal • tidak dikirim ke server',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget field(
  TextEditingController controller,
  String label,
  IconData icon, {
  bool secret = false,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: TextField(
    controller: controller,
    obscureText: secret,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: const OutlineInputBorder(),
    ),
  ),
);

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final app = context.read<AppCubit>();
    final admin = '${app.user?['role'] ?? 'petani'}' == 'admin';
    final pages = [
      DashboardPage(admin: admin),
      SensorPage(admin: admin),
      ReportPage(admin: admin),
      const ProfilePage(),
    ];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('AgriSense', style: TextStyle(fontWeight: FontWeight.w800)),
            Text(
              'Monitoring Sensor Pertanian Kabupaten Bandung',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: app.toggleTheme,
            icon: Icon(app.darkMode ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            onPressed: () => refreshWithFeedback(context, app),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          if (app.lastApiError != null)
            Material(
              color: Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                leading: const Icon(Icons.cloud_off_rounded),
                title: const Text('Gagal terhubung ke server'),
                subtitle: Text(app.lastApiError!),
                trailing: TextButton(
                  onPressed: () => app.refresh(),
                  child: const Text('Coba Lagi'),
                ),
              ),
            ),
          Container(
            width: double.infinity,
            color: app.online
                ? const Color(0xFFE4F3E8)
                : const Color(0xFFFFE9C7),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Text(
              app.online
                  ? 'Online | Sinkronisasi: ${app.lastSync}'
                  : 'Mode Offline | menampilkan data tersimpan | Sinkronisasi: ${app.lastSync}',
            ),
          ),
          Expanded(child: pages[index]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(icon: Icon(Icons.sensors), label: 'Sensor'),
          NavigationDestination(icon: Icon(Icons.assignment), label: 'Laporan'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final bool admin;
  const DashboardPage({super.key, required this.admin});
  @override
  Widget build(BuildContext context) {
    final app = context.read<AppCubit>();
    final ownReports = app.reports
        .where((report) => report.userId == int.tryParse('${app.user?['id']}'))
        .toList();
    return RefreshIndicator(
      onRefresh: () => refreshWithFeedback(context, app),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF176D50), Color(0xFF35A875)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${app.user?['name'] ?? 'Pengguna'}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    admin
                        ? 'Administrator | AgriSense Kabupaten Bandung'
                        : 'Petani | Pantau kondisi lahan Anda',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          if (admin)
            Row(
              children: [
                Expanded(
                  child: countCard('Sensor', app.sensors.length, Icons.sensors),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: countCard(
                    admin ? 'Semua laporan' : 'Laporan saya',
                    app.reports.length,
                    Icons.assignment,
                  ),
                ),
              ],
            ),
          if (admin)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Sensor terbaru',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          if (app.loading) const Center(child: CircularProgressIndicator()),
          if (admin && app.sensors.isEmpty && !app.loading)
            const Text('Belum ada data sensor.'),
          if (admin)
            ...app.sensors.take(3).map((sensor) => SensorCard(sensor: sensor)),
          if (!admin) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Laporan saya',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            if (ownReports.isEmpty && !app.loading)
              const Text('Belum ada laporan.'),
            ...ownReports.map(
              (report) => Card(
                child: ListTile(
                  leading: const Icon(Icons.assignment, color: Colors.green),
                  title: Text(
                    report.namaSensor ?? 'Sensor #${report.sensorId}',
                  ),
                  subtitle: Text(
                    '${report.deskripsi}\n${report.createdAt ?? ''}',
                  ),
                  isThreeLine: true,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Widget countCard(String label, int value, IconData icon) => Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Icon(icon, color: Colors.green),
        Text(
          '$value',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(label),
      ],
    ),
  ),
);

class SensorPage extends StatefulWidget {
  final bool admin;
  const SensorPage({super.key, required this.admin});
  @override
  State<SensorPage> createState() => _SensorPageState();
}

class _SensorPageState extends State<SensorPage> {
  final search = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final app = context.read<AppCubit>();
    final list = app.sensors
        .where(
          (s) => '${s.namaSensor} ${s.jenisSensor} ${s.lokasiLahan}'
              .toLowerCase()
              .contains(search.text.toLowerCase()),
        )
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari sensor',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: app.loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: app.refresh,
                  child: list.isEmpty
                      ? ListView(
                          children: const [
                            Center(
                              child: Padding(
                                padding: EdgeInsets.all(30),
                                child: Text('Data sensor kosong'),
                              ),
                            ),
                          ],
                        )
                      : ListView(
                          children: list
                              .map(
                                (s) => Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.sensors,
                                      color: Colors.green,
                                    ),
                                    title: Text(s.namaSensor),
                                    onTap: () => showSensorDetails(context, s),
                                    subtitle: Text(
                                      '${s.jenisSensor}\nLokasi: ${s.lokasiLahan}\nAmbang batas: ${s.ambangBatas ?? '-'}\n${s.deskripsi ?? ''}',
                                    ),
                                    isThreeLine: true,
                                    trailing: widget.admin
                                        ? PopupMenuButton<String>(
                                            onSelected: (v) => v == 'edit'
                                                ? editSensor(context, s)
                                                : removeSensor(context, s.id),
                                            itemBuilder: (_) => const [
                                              PopupMenuItem(
                                                value: 'edit',
                                                child: Text('Ubah'),
                                              ),
                                              PopupMenuItem(
                                                value: 'delete',
                                                child: Text('Hapus'),
                                              ),
                                            ],
                                          )
                                        : null,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                ),
        ),
        if (widget.admin)
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              onPressed: () => editSensor(context, null),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Sensor'),
            ),
          ),
      ],
    );
  }
}

Future<void> showSensorDetails(BuildContext context, Sensor sensor) async {
  var selected = sensor;
  final app = context.read<AppCubit>();
  if (app.online) {
    try {
      selected = await app.fetchSensor(sensor.id);
    } catch (_) {
      // Keep the locally cached sensor visible when the detail request fails.
    }
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(selected.namaSensor),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jenis: ${selected.jenisSensor}'),
          Text('Lokasi lahan: ${selected.lokasiLahan}'),
          Text('Ambang batas: ${selected.ambangBatas ?? '-'}'),
          Text('Deskripsi: ${selected.deskripsi ?? '-'}'),
          Text('Dibuat: ${selected.createdAt ?? '-'}'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}

Future<void> editSensor(BuildContext context, Sensor? sensor) async {
  final name = TextEditingController(text: sensor?.namaSensor),
      location = TextEditingController(text: sensor?.lokasiLahan),
      description = TextEditingController(text: sensor?.deskripsi),
      threshold = TextEditingController(text: sensor?.ambangBatas?.toString());
  String type = sensor?.jenisSensor ?? 'kelembapan tanah';
  await showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(sensor == null ? 'Tambah sensor' : 'Ubah sensor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nama sensor'),
              ),
              DropdownButtonFormField(
                initialValue: type,
                items: const ['kelembapan tanah', 'suhu', 'pH', 'curah hujan']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => type = v ?? type),
              ),
              TextField(
                controller: location,
                decoration: const InputDecoration(labelText: 'Lokasi lahan'),
              ),
              TextField(
                controller: threshold,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Ambang batas (opsional)',
                ),
              ),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (name.text.isEmpty ||
                  location.text.isEmpty ||
                  (threshold.text.isNotEmpty &&
                      int.tryParse(threshold.text) == null)) {
                message(
                  context,
                  'Isi nama dan lokasi. Ambang batas harus angka.',
                  error: true,
                );
                return;
              }
              try {
                final app = context.read<AppCubit>();
                await app.saveSensor(
                  id: sensor?.id,
                  name: name.text,
                  type: type,
                  location: location.text,
                  description: description.text,
                  threshold: threshold.text,
                );
                if (context.mounted) {
                  message(
                    context,
                    'Sensor tersimpan (HTTP ${app.lastActionStatusCode ?? 200}).',
                  );
                  Navigator.pop(dialogContext);
                }
              } catch (e) {
                if (context.mounted)
                  message(context, friendlyError(e), error: true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}

Future<void> removeSensor(BuildContext context, int id) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Hapus sensor?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (yes == true)
    try {
      final app = context.read<AppCubit>();
      await app.deleteSensor(id);
      if (context.mounted)
        message(
          context,
          'Sensor dihapus (HTTP ${app.lastActionStatusCode ?? 200}).',
        );
    } catch (e) {
      if (context.mounted) message(context, friendlyError(e), error: true);
    }
}

class ReportPage extends StatelessWidget {
  final bool admin;
  const ReportPage({super.key, required this.admin});
  @override
  Widget build(BuildContext context) {
    final app = context.read<AppCubit>();
    final visibleReports = admin
        ? app.reports
        : app.reports
              .where(
                (report) => report.userId == int.tryParse('${app.user?['id']}'),
              )
              .toList();
    final reportList = visibleReports
        .map(
          (r) => Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.assignment, color: Colors.green),
              title: Text(r.namaSensor ?? 'Sensor #${r.sensorId}'),
              subtitle: Text(
                '${r.deskripsi}\n${admin ? 'Petani: ${r.namaPetani ?? r.userId}' : ''}',
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'open' && r.fileUrl != null) {
                    final url = Uri.tryParse(r.fileUrl!);
                    final resolvedUrl = url != null && url.hasScheme
                        ? url
                        : Uri.parse(
                            '${ApiConfig.baseUrl.replaceFirst('/api', '')}/${r.fileUrl!.replaceFirst(RegExp(r'^/+'), '')}',
                          );
                    if (url != null)
                      await launchUrl(
                        resolvedUrl,
                        mode: LaunchMode.externalApplication,
                      );
                  }
                  if (v == 'edit') await editReportDialog(context, r);
                  if (v == 'delete') await removeReport(context, r.id);
                },
                itemBuilder: (_) => [
                  if (r.fileUrl != null)
                    const PopupMenuItem(
                      value: 'open',
                      child: Text('Lihat Bukti'),
                    ),
                  if (!admin && r.userId == int.tryParse('${app.user?['id']}'))
                    const PopupMenuItem(value: 'edit', child: Text('Ubah')),
                  if (admin || r.userId == int.tryParse('${app.user?['id']}'))
                    const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
          ),
        )
        .toList();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: app.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => refreshWithFeedback(context, app),
              child: visibleReports.isEmpty
                  ? ListView(
                      children: const [
                        Center(
                          child: Padding(
                            padding: EdgeInsets.all(30),
                            child: Text('Belum ada laporan'),
                          ),
                        ),
                      ],
                    )
                  : ListView(children: reportList),
            ),
      floatingActionButton: admin
          ? null
          : FloatingActionButton.extended(
              onPressed: () => newReport(context),
              icon: const Icon(Icons.add),
              label: const Text('Buat laporan'),
            ),
    );
  }
}

Future<void> newReport(BuildContext context) async {
  final app = context.read<AppCubit>();
  if (app.sensors.isEmpty) {
    message(context, 'Data sensor belum tersedia.', error: true);
    return;
  }
  final description = TextEditingController();
  int sensorId = app.sensors.first.id;
  PlatformFile? file;
  await showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Laporan kondisi sensor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: sensorId,
                items: app.sensors
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(s.namaSensor),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => sensorId = v ?? sensorId),
              ),
              TextField(
                controller: description,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi kondisi',
                ),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final result = await FilePicker.platform.pickFiles(
                    withData: true,
                    type: FileType.custom,
                    allowedExtensions: ['jpg', 'png', 'pdf'],
                  );
                  if (result != null)
                    setState(() => file = result.files.single);
                },
                icon: const Icon(Icons.attach_file),
                label: Text(file?.name ?? 'Pilih bukti (maks. 2 MB)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (description.text.trim().isEmpty || file == null) {
                message(
                  context,
                  'Deskripsi dan bukti wajib diisi.',
                  error: true,
                );
                return;
              }
              if (file!.size > 2 * 1024 * 1024) {
                message(context, 'Ukuran file maksimal 2 MB.', error: true);
                return;
              }
              if (![
                'jpg',
                'png',
                'pdf',
              ].contains(file!.extension?.toLowerCase())) {
                message(
                  context,
                  'Format bukti harus JPG, PNG, atau PDF.',
                  error: true,
                );
                return;
              }
              try {
                final app = context.read<AppCubit>();
                await app.sendReport(sensorId, description.text, file!);
                if (context.mounted) {
                  message(
                    context,
                    'Laporan terkirim (HTTP ${app.lastActionStatusCode ?? 201}).',
                  );
                  Navigator.pop(dialogContext);
                }
              } catch (e) {
                if (context.mounted)
                  message(context, friendlyError(e), error: true);
              }
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    ),
  );
}

Future<void> editReportDialog(BuildContext context, Laporan report) async {
  final app = context.read<AppCubit>();
  final description = TextEditingController(text: report.deskripsi);
  int sensorId = report.sensorId;
  PlatformFile? file;
  await showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Ubah laporan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: sensorId,
              items: app.sensors
                  .map(
                    (s) => DropdownMenuItem(
                      value: s.id,
                      child: Text(s.namaSensor),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => sensorId = value ?? sensorId),
            ),
            TextField(
              controller: description,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi kondisi'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final result = await FilePicker.platform.pickFiles(
                  withData: true,
                  type: FileType.custom,
                  allowedExtensions: ['jpg', 'png', 'pdf'],
                );
                if (result != null) setState(() => file = result.files.single);
              },
              icon: const Icon(Icons.attach_file),
              label: Text(file?.name ?? 'Ganti bukti (opsional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (description.text.trim().isEmpty) {
                message(context, 'Deskripsi wajib diisi.', error: true);
                return;
              }
              if (file != null && file!.size > 2 * 1024 * 1024) {
                message(context, 'Ukuran file maksimal 2 MB.', error: true);
                return;
              }
              if (file != null &&
                  ![
                    'jpg',
                    'png',
                    'pdf',
                  ].contains(file?.extension?.toLowerCase())) {
                message(
                  context,
                  'Format bukti harus JPG, PNG, atau PDF.',
                  error: true,
                );
                return;
              }
              try {
                final app = context.read<AppCubit>();
                await app.editReport(
                  report.id,
                  sensorId,
                  description.text,
                  file,
                );
                if (context.mounted) {
                  message(
                    context,
                    'Laporan diperbarui (HTTP ${app.lastActionStatusCode ?? 200}).',
                  );
                  Navigator.pop(dialogContext);
                }
              } catch (e) {
                if (context.mounted)
                  message(context, friendlyError(e), error: true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}

Future<void> removeReport(BuildContext context, int id) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Hapus laporan?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (yes == true)
    try {
      final app = context.read<AppCubit>();
      await app.deleteReport(id);
      if (context.mounted)
        message(
          context,
          'Laporan dihapus (HTTP ${app.lastActionStatusCode ?? 200}).',
        );
    } catch (e) {
      if (context.mounted) message(context, friendlyError(e), error: true);
    }
}
