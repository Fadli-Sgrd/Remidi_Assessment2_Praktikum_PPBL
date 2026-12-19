import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/laporan.dart';
import '../models/sensor.dart';

/// Centralizes REST endpoints, headers, response decoding, and request timeout.
class ApiService {
  ApiService();
  static const Duration timeout = Duration(seconds: 10);
  int? lastStatusCode;

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');
  Map<String, String> _headers(String token) => {
    'Accept': 'application/json',
    if (token.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  dynamic _decode(http.Response response) {
    lastStatusCode = response.statusCode;
    dynamic body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      body = response.body;
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = body is Map ? body['message']?.toString() : null;
      if ((message == null || message.isEmpty) &&
          body is Map &&
          body['errors'] is Map) {
        final errors = (body['errors'] as Map).values.expand(
          (value) => value is List ? value : [value],
        );
        message = errors.join(' ');
      }
      throw ApiException(
        response.statusCode,
        message ?? 'Permintaan gagal.',
        body,
      );
    }
    return body is Map && body.containsKey('data') ? body['data'] : body;
  }

  Future<dynamic> get(String path, {String token = ''}) async => _decode(
    await http.get(_uri(path), headers: _headers(token)).timeout(timeout),
  );

  Future<dynamic> post(
    String path, {
    String token = '',
    Map<String, String>? fields,
    Map<String, dynamic>? json,
  }) async {
    final headers = _headers(token);
    final response = json != null
        ? await http
              .post(
                _uri(path),
                headers: {...headers, 'Content-Type': 'application/json'},
                body: jsonEncode(json),
              )
              .timeout(timeout)
        : await http
              .post(_uri(path), headers: headers, body: fields)
              .timeout(timeout);
    return _decode(response);
  }

  Future<dynamic> patch(
    String path, {
    required String token,
    required Map<String, dynamic> json,
  }) async => _decode(
    await http
        .patch(
          _uri(path),
          headers: {..._headers(token), 'Content-Type': 'application/json'},
          body: jsonEncode(json),
        )
        .timeout(timeout),
  );

  Future<dynamic> delete(String path, {required String token}) async => _decode(
    await http.delete(_uri(path), headers: _headers(token)).timeout(timeout),
  );

  Future<dynamic> sendReport({
    required String token,
    required int sensorId,
    required String description,
    required PlatformFile file,
  }) => _multipart(
    '/laporan',
    token: token,
    fields: {'sensor_id': '$sensorId', 'deskripsi_laporan': description},
    file: file,
  );

  Future<dynamic> editReport({
    required String token,
    required int id,
    required int sensorId,
    required String description,
    PlatformFile? file,
  }) => _multipart(
    '/laporan/$id',
    token: token,
    fields: {
      '_method': 'PATCH',
      'sensor_id': '$sensorId',
      'deskripsi_laporan': description,
    },
    file: file,
  );

  Future<dynamic> _multipart(
    String path, {
    required String token,
    required Map<String, String> fields,
    PlatformFile? file,
  }) async {
    final request = http.MultipartRequest('POST', _uri(path))
      ..headers.addAll(_headers(token))
      ..fields.addAll(fields);
    if (file != null) {
      if (kIsWeb && file.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'file_bukti',
            file.bytes!,
            filename: file.name,
          ),
        );
      } else if (!kIsWeb && file.path != null) {
        request.files.add(
          await http.MultipartFile.fromPath('file_bukti', file.path!),
        );
      } else if (file.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'file_bukti',
            file.bytes!,
            filename: file.name,
          ),
        );
      }
    }
    final streamed = await request.send().timeout(timeout);
    return _decode(await http.Response.fromStream(streamed).timeout(timeout));
  }

  Future<List<Sensor>> getSensors({
    String token = '',
    String search = '',
  }) async {
    final data = await get(
      '/sensor?search=${Uri.encodeQueryComponent(search)}',
      token: token,
    );
    if (data is! List)
      throw const FormatException('Respons /api/sensor harus berupa array.');
    return data
        .map((item) => Sensor.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<Sensor> getSensor(int id, {String token = ''}) async {
    final data = await get('/sensor/$id', token: token);
    if (data is! Map) {
      throw const FormatException('Respons detail sensor harus berupa objek.');
    }
    return Sensor.fromJson(Map<String, dynamic>.from(data));
  }

  Future<List<Laporan>> getReports({required String token}) async {
    final data = await get('/laporan', token: token);
    if (data is! List)
      throw const FormatException('Respons /api/laporan harus berupa array.');
    return data
        .map((item) => Laporan.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic responseBody;
  const ApiException(this.statusCode, this.message, [this.responseBody]);
  @override
  String toString() => 'HTTP $statusCode: $message';
}
