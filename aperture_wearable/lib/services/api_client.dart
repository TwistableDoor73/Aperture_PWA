import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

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

  String? _cachedToken;

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    await _refreshToken();
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    return _send(() => http.get(uri, headers: _headers()));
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

      final message = decoded is Map<String, dynamic>
          ? (decoded['error']?.toString() ?? decoded['message']?.toString() ?? 'Request failed')
          : 'Request failed';
      throw ApiException(message, statusCode: status);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException('Unexpected response format from server');
    } catch (_) {
      throw ApiException('Connection error. Check network/API availability.');
    }
  }

  Future<void> _refreshToken() async {
    _cachedToken = await tokenProvider();
  }

  Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_cachedToken != null && _cachedToken!.isNotEmpty)
        'Authorization': 'Bearer $_cachedToken',
    };
  }
}
