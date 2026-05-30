import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../storage/secure_storage.dart';
import '../constants/api_endpoints.dart';

// ── Response wrapper ─────────────────────────────────────────────────────────

class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final int statusCode;

  const ApiResponse({
    required this.success,
    this.data,
    this.error,
    required this.statusCode,
  });

  factory ApiResponse.ok(T data, int statusCode) => ApiResponse(
        success: true,
        data: data,
        statusCode: statusCode,
      );

  factory ApiResponse.err(String error, int statusCode) => ApiResponse(
        success: false,
        error: error,
        statusCode: statusCode,
      );
}

// ── Api Client ───────────────────────────────────────────────────────────────

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();
  factory ApiClient() => instance;

  final _client = http.Client();
  final SecureStorage _storage = SecureStorage();

  // ── Headers ──────────────────────────────────────────────────────────────

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (auth) {
      final token = await _storage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // ── Token Refresh ────────────────────────────────────────────────────────

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _client.post(
        Uri.parse(ApiEndpoints.refreshToken),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _storage.saveTokens(
          accessToken: data['access_token'],
          refreshToken: data['refresh_token'] ?? refreshToken,
        );
        return true;
      }

      // Refresh failed — clear tokens, force re-login
      await _storage.clearAll();
      return false;

    } catch (e) {
      debugPrint('Token refresh failed: $e');
      return false;
    }
  }

  // ── GET ───────────────────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> get(
    String url, {
    Map<String, String>? queryParams,
    bool auth = true,
  }) async {
    try {
      var uri = Uri.parse(url);
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final headers = await _headers(auth: auth);
      var response = await _client.get(uri, headers: headers);

      // Token expired — try refresh once
      if (response.statusCode == 401 && auth) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          final newHeaders = await _headers(auth: auth);
          response = await _client.get(uri, headers: newHeaders);
        }
      }

      return _handleResponse(response);
    } on SocketException {
      return ApiResponse.err('No internet connection', 0);
    } on HttpException {
      return ApiResponse.err('Server error', 0);
    } catch (e) {
      return ApiResponse.err('Something went wrong: $e', 0);
    }
  }

  // ── POST ──────────────────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> post(
    String url, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    try {
      final headers = await _headers(auth: auth);
      var response = await _client.post(
        Uri.parse(url),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );

      // Token expired — try refresh once
      if (response.statusCode == 401 && auth) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          final newHeaders = await _headers(auth: auth);
          response = await _client.post(
            Uri.parse(url),
            headers: newHeaders,
            body: body != null ? jsonEncode(body) : null,
          );
        }
      }

      return _handleResponse(response);
    } on SocketException {
      return ApiResponse.err('No internet connection', 0);
    } catch (e) {
      return ApiResponse.err('Something went wrong: $e', 0);
    }
  }

  // ── PUT ───────────────────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> put(
    String url, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    try {
      final headers = await _headers(auth: auth);
      var response = await _client.put(
        Uri.parse(url),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );

      if (response.statusCode == 401 && auth) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          final newHeaders = await _headers(auth: auth);
          response = await _client.put(
            Uri.parse(url),
            headers: newHeaders,
            body: body != null ? jsonEncode(body) : null,
          );
        }
      }

      return _handleResponse(response);
    } on SocketException {
      return ApiResponse.err('No internet connection', 0);
    } catch (e) {
      return ApiResponse.err('Something went wrong: $e', 0);
    }
  }

  // ── DELETE ────────────────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> delete(
    String url, {
    bool auth = true,
  }) async {
    try {
      final headers = await _headers(auth: auth);
      var response = await _client.delete(Uri.parse(url), headers: headers);

      if (response.statusCode == 401 && auth) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          final newHeaders = await _headers(auth: auth);
          response = await _client.delete(Uri.parse(url), headers: newHeaders);
        }
      }

      return _handleResponse(response);
    } on SocketException {
      return ApiResponse.err('No internet connection', 0);
    } catch (e) {
      return ApiResponse.err('Something went wrong: $e', 0);
    }
  }

  // ── Multipart (file upload) ───────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> uploadFile(
    String url, {
    required String filePath,
    required String fieldName,
    Map<String, String>? fields,
  }) async {
    try {
      final token = await _storage.getAccessToken();
      final request = http.MultipartRequest('POST', Uri.parse(url));

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));

      if (fields != null) {
        request.fields.addAll(fields);
      }

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      return _handleResponse(response);

    } on SocketException {
      return ApiResponse.err('No internet connection', 0);
    } catch (e) {
      return ApiResponse.err('Upload failed: $e', 0);
    }
  }

  // ── Response Handler ─────────────────────────────────────────────────────

  ApiResponse<Map<String, dynamic>> _handleResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse.ok(body, response.statusCode);
      }

      // Extract error message from FastAPI response
      final error = body['detail'] ?? body['message'] ?? 'Unknown error';
      return ApiResponse.err(error.toString(), response.statusCode);

    } catch (e) {
      return ApiResponse.err('Invalid response from server', response.statusCode);
    }
  }
}
