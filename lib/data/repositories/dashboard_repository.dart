import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/api_endpoints.dart';
import '../../core/storage/secure_storage.dart';

class DashboardRepository {
  final http.Client _client;
  final SecureStorage storage;

  DashboardRepository({http.Client? client, required this.storage})
      : _client = client ?? http.Client();

  // ─── GET /api/dashboard ──────────────────────────────────────────────────

Future<Either<String, Map<String, dynamic>>> getDashboard() async {
  try {
    final token = await storage.getAccessToken();
    print('🔑 TOKEN: $token');

    final response = await _client
        .get(
          Uri.parse(ApiEndpoints.dashboard),
          headers: _headers(token!),
        )
        .timeout(const Duration(seconds: 20));

    // ← YEH ADD KARO
    print('📡 STATUS: ${response.statusCode}');
    print('📡 BODY: ${response.body}');

    return _handle(response);
  } catch (e) {
    return Left(_netErr(e));
  }
}
  // ─── GET /api/dashboard/stats ────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getStats() async {
    try {
      final token = await storage.getAccessToken();
      if (token == null) return const Left('Unauthenticated.');

      final response = await _client
          .get(
            Uri.parse(ApiEndpoints.dashboardStats),
            headers: _headers(token),
          )
          .timeout(const Duration(seconds: 15));

      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── GET /api/dashboard/notifications ───────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getNotifications({
    bool unreadOnly = false,
    int limit = 20,
  }) async {
    try {
      final token = await storage.getAccessToken();
      if (token == null) return const Left('Unauthenticated.');

      final uri = Uri.parse(ApiEndpoints.notifications).replace(
        queryParameters: {
          'unread_only': unreadOnly.toString(),
          'limit': limit.toString(),
        },
      );

      final response = await _client
          .get(uri, headers: _headers(token))
          .timeout(const Duration(seconds: 15));

      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── POST /api/dashboard/notifications/{id}/mark-read ───────────────────

  Future<Either<String, Map<String, dynamic>>> markNotificationRead(
      int notificationId) async {
    try {
      final token = await storage.getAccessToken();
      if (token == null) return const Left('Unauthenticated.');

      final response = await _client
          .post(
            Uri.parse('${ApiEndpoints.notifications}/$notificationId/mark-read'),
            headers: _headers(token),
          )
          .timeout(const Duration(seconds: 10));

      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  Map<String, String> _headers(String token) => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Either<String, Map<String, dynamic>> _handle(http.Response res) {
    final body = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return Right(body as Map<String, dynamic>);
    }
    if (res.statusCode == 401) {
      return const Left('Session expired. Please login again.');
    }
    final detail = body['detail'];
    return Left(detail is String ? detail : 'Error ${res.statusCode}');
  }

  String _netErr(dynamic e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('timeout')) return 'Request timed out.';
    if (msg.contains('socket') || msg.contains('connection')) {
      return 'No internet connection.';
    }
    return 'Network error. Please try again.';
  }
}