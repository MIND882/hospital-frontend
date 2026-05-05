import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/api_endpoints.dart';

/// Auth Repository — wraps all /api/auth/* endpoints
/// Returns Either<String, Map> — Left = error message, Right = response data
class AuthRepository {
  final http.Client _client;

  AuthRepository({http.Client? client}) : _client = client ?? http.Client();

  // ─── Send OTP ─────────────────────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> sendOtp(String phone) async {
    try {
      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.sendOtp),
            headers: _jsonHeaders(),
            body: jsonEncode({'phone': phone}),
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } catch (e) {
      return Left(_networkError(e));
    }
  }

  // ─── Resend OTP ───────────────────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> resendOtp(String phone) async {
    try {
      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.resendOtp),
            headers: _jsonHeaders(),
            body: jsonEncode({'phone': phone}),
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } catch (e) {
      return Left(_networkError(e));
    }
  }

  // ─── Verify OTP ───────────────────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> verifyOtp(
    String phone,
    String otp,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.verifyOtp),
            headers: _jsonHeaders(),
            body: jsonEncode({'phone': phone, 'otp': otp}),
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } catch (e) {
      return Left(_networkError(e));
    }
  }

  // ─── Complete Profile ─────────────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> completeProfile({
    required String token,
    required String phone,
    required String name,
    int? age,
    String? gender,
    String? bloodGroup,
    String? email,
  }) async {
    try {
      final body = <String, dynamic>{'phone': phone, 'name': name};
      if (age != null) body['age'] = age;
      if (gender != null) body['gender'] = gender;
      if (bloodGroup != null) body['blood_group'] = bloodGroup;
      if (email != null && email.isNotEmpty) body['email'] = email;

      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.completeProfile),
            headers: _jsonHeaders(token: token),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } catch (e) {
      return Left(_networkError(e));
    }
  }

  // ─── Refresh Token ────────────────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> refreshToken(
    String refreshToken,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.refreshToken),
            headers: _jsonHeaders(),
            body: jsonEncode({'refresh_token': refreshToken}),
          )
          .timeout(const Duration(seconds: 15));

      return _handleResponse(response);
    } catch (e) {
      return Left(_networkError(e));
    }
  }

  // ─── Get Me ───────────────────────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getMe(String token) async {
    try {
      final response = await _client
          .get(
            Uri.parse(ApiEndpoints.me),
            headers: _jsonHeaders(token: token),
          )
          .timeout(const Duration(seconds: 15));

      return _handleResponse(response);
    } catch (e) {
      return Left(_networkError(e));
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> logout(String token) async {
    try {
      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.logout),
            headers: _jsonHeaders(token: token),
          )
          .timeout(const Duration(seconds: 10));

      return _handleResponse(response);
    } catch (e) {
      return Left(_networkError(e));
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  Map<String, String> _jsonHeaders({String? token}) {
    final headers = {'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';
    return headers;
  }

  Either<String, Map<String, dynamic>> _handleResponse(http.Response response) {
    final body = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Right(body as Map<String, dynamic>);
    }

    // Parse error from FastAPI detail field
    final detail = body['detail'];
    if (detail is String) {
      if (response.statusCode == 429) {
        return Left('429: $detail');
      }
      return Left(detail);
    }

    return Left('Something went wrong. (${response.statusCode})');
  }

  String _networkError(dynamic e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('timeout')) return 'Request timed out. Check your connection.';
    if (msg.contains('socket') || msg.contains('connection')) {
      return 'No internet connection.';
    }
    return 'Network error. Please try again.';
  }
}