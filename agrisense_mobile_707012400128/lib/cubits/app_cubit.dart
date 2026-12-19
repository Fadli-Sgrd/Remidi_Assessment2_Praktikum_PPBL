import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/laporan.dart';
import '../models/sensor.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

class AppState {
  final int revision;
  const AppState(this.revision);
}

class AppCubit extends Cubit<AppState> {
  AppCubit() : super(const AppState(0));
  int _revision = 0;
  void _publish() {
    if (!isClosed) emit(AppState(++_revision));
  }

  final ApiService _api = ApiService();
  final List<Sensor> sensors = [];
  final List<Laporan> reports = [];
  Map<String, dynamic>? user;
  String token = '';
  bool loading = false;
  bool initialized = false;
  bool online = true;
  bool isDemo = false;
  bool darkMode = false;
  String lastSync = 'Belum pernah';
  String? lastApiError;
  int? lastActionStatusCode;
  SharedPreferences? prefs;
  LocalStorageService? _storage;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _wasOnline = false;

  Future<void> init() async {
    final startupStartedAt = DateTime.now();
    prefs = await SharedPreferences.getInstance();
    _storage = LocalStorageService(prefs!);
    token = prefs!.getString('token') ?? '';
    final savedUser = prefs!.getString('user');
    if (savedUser != null)
      user = Map<String, dynamic>.from(jsonDecode(savedUser));
    darkMode = prefs!.getBool('darkMode') ?? false;
    lastSync = prefs!.getString('lastSync') ?? 'Belum pernah';
    _readCache();
    await _checkConnection();
    _wasOnline = online;
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) async {
      if (isDemo) {
        online = false;
        _publish();
        return;
      }
      final connected = !results.contains(ConnectivityResult.none);
      final returnedOnline = connected && !_wasOnline;
      online = connected;
      _wasOnline = connected;
      _publish();
      if (returnedOnline && token.isNotEmpty) await refresh();
    });
    if (token.isNotEmpty) {
      if (online) await _verifySession();
      if (token.isNotEmpty) await refresh();
    }
    final splashTimeLeft =
        const Duration(milliseconds: 2200) -
        DateTime.now().difference(startupStartedAt);
    if (splashTimeLeft > Duration.zero) {
      await Future<void>.delayed(splashTimeLeft);
    }
    initialized = true;
    _publish();
  }

  Future<void> _verifySession() async {
    try {
      final currentUser = await _api.get('/me', token: token);
      if (currentUser is Map) {
        final profile = currentUser['user'] is Map
            ? currentUser['user']
            : currentUser;
        user = User.fromJson(Map<String, dynamic>.from(profile as Map))
            .toJson();
        await prefs?.setString('user', jsonEncode(user));
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401) await logout(localOnly: true);
    } catch (_) {}
  }

  Future<T> _authorized<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on ApiException catch (error) {
      if (error.statusCode == 401) await logout(localOnly: true);
      rethrow;
    }
  }

  void _readCache() {
    final savedSensors = _storage?.getJsonList('sensors');
    final savedReports = _storage?.getJsonList('reports');
    if (savedSensors != null) {
      sensors
        ..clear()
        ..addAll(
          savedSensors.map(
            (e) => Sensor.fromJson(Map<String, dynamic>.from(e as Map)),
          ),
        );
    }
    if (savedReports != null) {
      reports
        ..clear()
        ..addAll(
          savedReports.map(
            (e) => Laporan.fromJson(Map<String, dynamic>.from(e as Map)),
          ),
        );
    }
  }

  Future<void> _saveCache() async {
    await _storage?.setJsonList(
      'sensors',
      sensors.map((e) => e.toJson()).toList(),
    );
    await _storage?.setJsonList(
      'reports',
      reports.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> _checkConnection() async {
    final result = await Connectivity().checkConnectivity();
    online = !result.contains(ConnectivityResult.none);
    _publish();
  }

  Future<void> login(String email, String password) async {
    final data = await _api.post(
      '/login',
      fields: {'email': email, 'password': password},
    ) as Map;
    lastActionStatusCode = _api.lastStatusCode;
    token = '${data['token'] ?? ''}';
    user = User.fromJson(Map<String, dynamic>.from(data['user'] ?? {}))
        .toJson();
    await prefs!.setString('token', token);
    await prefs!.setString('user', jsonEncode(user));
    await refresh();
    _publish();
  }

  void enterPreview({required bool admin}) {
    isDemo = true;
    online = false;
    lastApiError = null;
    lastSync = 'Pratinjau lokal';
    token = 'preview-only';
    user = {
      'id': admin ? 1 : 7,
      'name': admin ? 'Admin AgriSense' : 'Fadli Sugiardi',
      'email': admin ? 'admin@demo.local' : 'petani@demo.local',
      'role': admin ? 'admin' : 'petani',
    };
    sensors
      ..clear()
      ..addAll([
        Sensor(
          id: 101,
          namaSensor: 'Kelembapan Blok A',
          jenisSensor: 'kelembapan tanah',
          lokasiLahan: 'Desa Cibodas · Lahan 01',
          deskripsi: 'Sensor area persemaian padi',
          ambangBatas: 35,
          createdAt: '2026-12-18T08:30:00Z',
        ),
        Sensor(
          id: 102,
          namaSensor: 'Suhu Greenhouse',
          jenisSensor: 'suhu',
          lokasiLahan: 'Desa Cibodas · Greenhouse',
          deskripsi: 'Pemantauan suhu tanaman cabai',
          ambangBatas: 30,
          createdAt: '2026-12-17T10:15:00Z',
        ),
        Sensor(
          id: 103,
          namaSensor: 'pH Lahan Utara',
          jenisSensor: 'pH',
          lokasiLahan: 'Desa Mekarwangi · Lahan 03',
          deskripsi: 'Pemantauan kualitas tanah',
          ambangBatas: 7,
          createdAt: '2026-12-16T06:45:00Z',
        ),
        Sensor(
          id: 104,
          namaSensor: 'Curah Hujan',
          jenisSensor: 'curah hujan',
          lokasiLahan: 'Desa Mekarwangi · Pos Utama',
          deskripsi: 'Pengukur curah hujan harian',
          ambangBatas: 80,
          createdAt: '2026-12-15T12:00:00Z',
        ),
      ]);
    reports
      ..clear()
      ..addAll([
        Laporan(
          id: 201,
          userId: 7,
          sensorId: 101,
          deskripsi: 'Pembacaan kelembapan turun cukup cepat sejak pagi.',
          namaPetani: 'Fadli Sugiardi',
          namaSensor: 'Kelembapan Blok A',
          lokasiLahan: 'Desa Cibodas · Lahan 01',
          namaFile: 'foto_lahan.jpg',
          createdAt: '2026-12-19T07:20:00Z',
        ),
        Laporan(
          id: 202,
          userId: 8,
          sensorId: 102,
          deskripsi: 'Sensor suhu perlu diperiksa; angka tidak berubah.',
          namaPetani: 'Siti Nurhaliza',
          namaSensor: 'Suhu Greenhouse',
          lokasiLahan: 'Desa Cibodas · Greenhouse',
          createdAt: '2026-12-19T06:10:00Z',
        ),
      ]);
    initialized = true;
    _publish();
  }

  Future<void> register(
    String name,
    String email,
    String password,
    String confirmation,
  ) async {
    await _api.post(
      '/register',
      fields: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': confirmation,
      },
    );
    lastActionStatusCode = _api.lastStatusCode;
  }

  Future<void> logout({bool localOnly = false}) async {
    if (!isDemo && !localOnly && token.isNotEmpty && online) {
      try {
        await _api.post('/logout', token: token);
      } on ApiException catch (error) {
        if (error.statusCode != 401) rethrow;
      } catch (_) {}
    }
    token = '';
    user = null;
    isDemo = false;
    await prefs?.remove('token');
    await prefs?.remove('user');
    reports.clear();
    await _storage?.setJsonList('reports', const []);
    _publish();
  }

  Future<void> refresh({String search = ''}) async {
    if (isDemo) {
      online = false;
      loading = false;
      _publish();
      return;
    }
    loading = true;
    _publish();
    await _checkConnection();
    if (online) {
      try {
        final freshSensors = await _api.getSensors(
          token: token,
          search: search,
        );
        final freshReports = token.isNotEmpty
            ? await _api.getReports(token: token)
            : null;
        sensors
          ..clear()
          ..addAll(freshSensors);
        if (freshReports != null)
          reports
            ..clear()
            ..addAll(freshReports);
        lastSync = DateTime.now().toLocal().toString().substring(0, 16);
        lastApiError = null;
        await prefs?.setString('lastSync', lastSync);
        await _saveCache();
      } on ApiException catch (error) {
        if (error.statusCode == 401 && token.isNotEmpty)
          await logout(localOnly: true);
        _readCache();
        lastApiError = error.toString();
      } catch (_) {
        _readCache();
        lastApiError =
            'Server tidak dapat dihubungi. Data tersimpan tetap ditampilkan.';
      }
    }
    loading = false;
    _publish();
  }

  Future<void> saveSensor({
    int? id,
    required String name,
    required String type,
    required String location,
    String description = '',
    String threshold = '',
  }) async {
    if (!online) throw Exception('Perubahan hanya dapat dilakukan saat online');
    final fields = {
      'nama_sensor': name,
      'jenis_sensor': type,
      'lokasi_lahan': location,
      'deskripsi': description,
      'ambang_batas': threshold,
    };
    if (id == null) {
      await _authorized(() => _api.post('/sensor', token: token, json: fields));
    } else {
      await _authorized(
        () => _api.patch('/sensor/$id', token: token, json: fields),
      );
    }
    lastActionStatusCode = _api.lastStatusCode;
    await refresh();
  }

  Future<void> deleteSensor(int id) async {
    if (!online) throw Exception('Perubahan hanya dapat dilakukan saat online');
    await _authorized(() => _api.delete('/sensor/$id', token: token));
    lastActionStatusCode = _api.lastStatusCode;
    await refresh();
  }

  Future<Sensor> fetchSensor(int id) async => _api.getSensor(id, token: token);

  Future<void> sendReport(
    int sensorId,
    String description,
    PlatformFile file,
  ) async {
    if (!online) throw Exception('Perubahan hanya dapat dilakukan saat online');
    await _authorized(
      () => _api.sendReport(
        token: token,
        sensorId: sensorId,
        description: description,
        file: file,
      ),
    );
    lastActionStatusCode = _api.lastStatusCode;
    await refresh();
  }

  Future<void> deleteReport(int id) async {
    if (!online) throw Exception('Perubahan hanya dapat dilakukan saat online');
    await _authorized(() => _api.delete('/laporan/$id', token: token));
    lastActionStatusCode = _api.lastStatusCode;
    await refresh();
  }

  Future<void> editReport(
    int id,
    int sensorId,
    String description,
    PlatformFile? file,
  ) async {
    if (!online) throw Exception('Perubahan hanya dapat dilakukan saat online');
    await _authorized(
      () => _api.editReport(
        token: token,
        id: id,
        sensorId: sensorId,
        description: description,
        file: file,
      ),
    );
    lastActionStatusCode = _api.lastStatusCode;
    await refresh();
  }

  Future<void> toggleTheme() async {
    darkMode = !darkMode;
    await prefs?.setBool('darkMode', darkMode);
    _publish();
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }
}
