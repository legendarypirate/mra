import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Local override: `flutter run --dart-define=API_URL=http://localhost:4100`
/// Debug: Android emulator → host machine (`10.0.2.2:4100`). Release/store: production API.
const _defaultDevApiUrl = 'http://10.0.2.2:4100';
const _defaultProdApiUrl = 'https://mraapi.teensclub.mn';

const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: kReleaseMode ? _defaultProdApiUrl : _defaultDevApiUrl,
);

class ApiException implements Exception {
  final int? status;
  final String message;
  const ApiException(this.message, [this.status]);

  @override
  String toString() => message;
}

/// /api/app руу хандах цорын ганц client. JWT-г secure storage-д хадгална.
/// Token-той хүсэлт 401 буцаавал [onUnauthorized] дуудагдана (автоматаар гаргах).
class ApiClient {
  static const _tokenKey = 'mra-hr-token';
  static const _timeout = Duration(seconds: 15);

  final String baseUrl;
  final FlutterSecureStorage _storage;
  final http.Client _http;
  String? _token;
  void Function()? onUnauthorized;

  ApiClient({
    String? baseUrl,
    FlutterSecureStorage? storage,
    http.Client? client,
  }) : baseUrl = (baseUrl ?? apiUrl).replaceAll(RegExp(r'/+$'), ''),
       _storage = storage ?? const FlutterSecureStorage(),
       _http = client ?? http.Client();

  bool get hasToken => _token != null;

  Future<void> loadToken() async {
    try {
      _token = await _storage.read(key: _tokenKey);
    } catch (_) {
      _token = null;
    }
  }

  Future<void> setToken(String? token) async {
    _token = token;
    try {
      if (token == null) {
        await _storage.delete(key: _tokenKey);
      } else {
        await _storage.write(key: _tokenKey, value: token);
      }
    } catch (_) {
      // Хадгалж чадаагүй ч энэ session-д token санах ойд байна
    }
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);
  Future<dynamic> post(String path, [Object? body]) =>
      _send('POST', path, body: body);
  Future<dynamic> put(String path, Object body) =>
      _send('PUT', path, body: body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/app$path',
    ).replace(queryParameters: query == null || query.isEmpty ? null : query);
    final sentToken = _token;
    http.Request build() {
      final request = http.Request(method, uri)
        ..headers['Accept'] = 'application/json';
      if (sentToken != null) {
        request.headers['Authorization'] = 'Bearer $sentToken';
      }
      if (body != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.body = jsonEncode(body);
      }
      return request;
    }

    http.Response? res;
    // Сервер сул байсан keep-alive холболтыг хаачихсан байвал (Node 5 сек)
    // хариу ирэхээс өмнө холболт тасарна: шинэ холболтоор нэг удаа дахин илгээнэ.
    for (var attempt = 0; res == null; attempt++) {
      try {
        res = await http.Response.fromStream(
          await _http.send(build()).timeout(_timeout),
        ).timeout(_timeout);
      } on TimeoutException {
        throw const ApiException('Сервер хариу өгсөнгүй. Дахин оролдоно уу.');
      } on http.ClientException catch (e) {
        if (kDebugMode) {
          debugPrint('API $method $path (try ${attempt + 1}): $e');
        }
        if (attempt == 0) continue;
        throw const ApiException(
          'Сервертэй холбогдож чадсангүй. Интернэт холболтоо шалгана уу.',
        );
      } catch (e) {
        if (kDebugMode) debugPrint('API $method $path: $e');
        throw const ApiException(
          'Сервертэй холбогдож чадсангүй. Интернэт холболтоо шалгана уу.',
        );
      }
    }

    dynamic data;
    final text = utf8.decode(res.bodyBytes);
    if (text.isNotEmpty) {
      try {
        data = jsonDecode(text);
      } catch (_) {
        data = null;
      }
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    // Хуучирсан эсвэл хүчингүй болсон token: хадгалсан token-оо л устгана
    if (res.statusCode == 401 && sentToken != null && sentToken == _token) {
      await setToken(null);
      onUnauthorized?.call();
    }
    final message = data is Map && data['message'] is String
        ? data['message'] as String
        : 'Алдаа гарлаа (${res.statusCode}).';
    throw ApiException(message, res.statusCode);
  }
}
