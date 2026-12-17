import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'app_http_client.dart';

typedef Json = Map<String, dynamic>;
List<Json> rows(dynamic value) => (value as List).cast<Json>();

/// All requests use the same token and the app-wide expiry and timeout policy.
class PortalApi {
  PortalApi(this.token, {http.Client? client})
    : client = client ?? AppHttpClient.shared;
  final String token;
  final http.Client client;
  Future<Json> get(String path, [Map<String, String>? query]) =>
      _request('GET', path, query: query);
  Future<Json> post(String path, [Json? body]) =>
      _request('POST', path, body: body);
  Future<List<Json>> getList(String path) async =>
      rows(await _send('GET', path));
  Future<Json> _request(
    String method,
    String path, {
    Json? body,
    Map<String, String>? query,
  }) async => (await _send(method, path, body: body, query: query)) as Json;
  Future<Object> _send(
    String method,
    String path, {
    Json? body,
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}$path',
    ).replace(queryParameters: query);
    final request = http.Request(method, uri);
    request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await http.Response.fromStream(await client.send(request));
    final ok = response.statusCode >= 200 && response.statusCode < 300;
    dynamic result;
    try {
      result = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      result = null;
    }
    if (ok && (result is Json || result is List)) return result;
    final reason = result is Json ? result['message'] : null;
    throw Exception(
      reason is List
          ? reason.join(', ')
          : reason ?? 'Lỗi máy chủ (${response.statusCode})',
    );
  }
}
