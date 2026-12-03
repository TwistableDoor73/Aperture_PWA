import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.tokenProvider,
  });

  final String baseUrl;
  final Future<String?> Function() tokenProvider;

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    await refreshToken();
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    return _send(() => http.get(uri, headers: _headers()));
  }

  Future<dynamic> post(String path, {Object? body}) async {
    await refreshToken();
    final uri = Uri.parse('$baseUrl$path');
    return _send(() => http.post(uri, headers: _headers(), body: jsonEncode(body ?? {})));
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    await refreshToken();
    final uri = Uri.parse('$baseUrl$path');
    return _send(() => http.patch(uri, headers: _headers(), body: jsonEncode(body ?? {})));
  }

  Future<dynamic> delete(String path) async {
    await refreshToken();
    final uri = Uri.parse('$baseUrl$path');
    return _send(() => http.delete(uri, headers: _headers()));
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 15));
      final status = response.statusCode;
      final raw = response.body;
      final dynamic decoded = raw.isEmpty ? {} : jsonDecode(raw);

      if (status >= 200 && status < 300) {
        return decoded;
      }

      final errorMessage = decoded is Map<String, dynamic>
          ? (decoded['error']?.toString() ?? decoded['message']?.toString() ?? 'Request failed')
          : 'Request failed';

      throw ApiException(errorMessage, statusCode: status);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException('Unexpected response format from server');
    } catch (_) {
      throw ApiException('Connection error. Check network availability.');
    }
  }

  Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_cachedToken != null && _cachedToken!.isNotEmpty) 'Authorization': 'Bearer $_cachedToken',
    };
  }

  String? _cachedToken;

  Future<void> refreshToken() async {
    _cachedToken = await tokenProvider();
  }
}
