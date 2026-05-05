import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/api_endpoints.dart';
import '../../core/storage/secure_storage.dart';
import '../../features/appointments/bloc/appointment_state.dart';

class AppointmentRepository {
  final http.Client _client;
  final SecureStorage _storage;

  AppointmentRepository({
    http.Client? client,
    required SecureStorage storage,
  })  : _client = client ?? http.Client(),
        _storage = storage;

  // ─── POST /api/appointments/search ──────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> searchDoctors(
    SearchFilter filter, {
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final body = {
        'location': filter.location.isEmpty ? 'Mumbai' : filter.location,
        'specialty': filter.specialty,
        'preferred_date': _formatDate(filter.preferredDate),
        'budget_min': filter.budgetMin,
        'budget_max': filter.budgetMax,
        'sort_by': filter.sortBy,
        'page': page,
        'limit': limit,
      };
      if (filter.timePreference != null) {
        body['preferred_time'] = filter.timePreference!;
      }
      if (filter.userLat != null) body['user_lat'] = filter.userLat!;
      if (filter.userLng != null) body['user_lng'] = filter.userLng!;
      if (filter.insuranceProvider != null) {
        body['insurance_provider'] = filter.insuranceProvider!;
      }

      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.searchDoctors),
            headers: await _jsonHeaders(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      return _handle(response);
    } catch (e) {
      return Left(_netError(e));
    }
  }

  // ─── GET /api/appointments/doctors/{id}/slots ────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getDoctorSlots({
    required int doctorId,
    required DateTime date,
    String? timePreference,
  }) async {
    try {
      final params = {'date': _formatDate(date)};
      if (timePreference != null) params['time_preference'] = timePreference;

      final uri = Uri.parse(
              '${ApiEndpoints.appointments}/doctors/$doctorId/slots')
          .replace(queryParameters: params);

      final response = await _client
          .get(uri, headers: await _jsonHeaders())
          .timeout(const Duration(seconds: 15));

      return _handle(response);
    } catch (e) {
      return Left(_netError(e));
    }
  }

  // ─── POST /api/appointments/book ─────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> bookAppointment({
    required int doctorId,
    required int slotId,
    required DateTime date,
    required String paymentMethod,
    String? reason,
    List<String> symptoms = const [],
    String consultationType = 'in-person',
    bool isEmergency = false,
  }) async {
    try {
      final token = await _storage.getAccessToken();
      if (token == null) return const Left('Please login to book appointments.');

      final body = {
        'doctor_id': doctorId,
        'slot_id': slotId,
        'date': _formatDate(date),
        'payment_method': paymentMethod,
        'symptoms': symptoms,
        'consultation_type': consultationType,
        'is_emergency': isEmergency,
      };
      if (reason != null && reason.isNotEmpty) body['reason'] = reason;

      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.bookAppointment),
            headers: await _jsonHeaders(token: token),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      return _handle(response);
    } catch (e) {
      return Left(_netError(e));
    }
  }

  // ─── GET /api/appointments/user/{userId} ─────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getUserAppointments({
    required int userId,
    String? status,
    bool upcomingOnly = false,
  }) async {
    try {
      final token = await _storage.getAccessToken();
      if (token == null) return const Left('Unauthenticated.');

      final params = <String, String>{
        'upcoming_only': upcomingOnly.toString(),
      };
      if (status != null) params['status'] = status;

      final uri = Uri.parse('${ApiEndpoints.appointments}/user/$userId')
          .replace(queryParameters: params);

      final response = await _client
          .get(uri, headers: await _jsonHeaders(token: token))
          .timeout(const Duration(seconds: 20));

      return _handle(response);
    } catch (e) {
      return Left(_netError(e));
    }
  }

  // ─── GET /api/appointments/{id} ──────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getAppointmentDetail(
      String appointmentId) async {
    try {
      final token = await _storage.getAccessToken();
      final response = await _client
          .get(
            Uri.parse('${ApiEndpoints.appointments}/$appointmentId'),
            headers: await _jsonHeaders(token: token),
          )
          .timeout(const Duration(seconds: 15));

      return _handle(response);
    } catch (e) {
      return Left(_netError(e));
    }
  }

  // ─── POST /api/appointments/cancel ───────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> cancelAppointment(
    String appointmentId, {
    String? reason,
  }) async {
    try {
      final token = await _storage.getAccessToken();
      if (token == null) return const Left('Unauthenticated.');

      final body = <String, dynamic>{'appointment_id': appointmentId};
      if (reason != null) body['reason'] = reason;

      final response = await _client
          .post(
            Uri.parse(ApiEndpoints.cancelAppointment),
            headers: await _jsonHeaders(token: token),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      return _handle(response);
    } catch (e) {
      return Left(_netError(e));
    }
  }

  // ─── POST /api/appointments/{id}/reschedule ───────────────────────────────

  Future<Either<String, Map<String, dynamic>>> rescheduleAppointment({
    required String appointmentId,
    required int newSlotId,
    required DateTime newDate,
  }) async {
    try {
      final token = await _storage.getAccessToken();
      if (token == null) return const Left('Unauthenticated.');

      final uri = Uri.parse(
              '${ApiEndpoints.appointments}/$appointmentId/reschedule')
          .replace(queryParameters: {
        'new_slot_id': newSlotId.toString(),
        'new_date': _formatDate(newDate),
      });

      final response = await _client
          .post(uri, headers: await _jsonHeaders(token: token))
          .timeout(const Duration(seconds: 20));

      return _handle(response);
    } catch (e) {
      return Left(_netError(e));
    }
  }

  // ─── GET /api/appointments/stats ─────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getStats() async {
    try {
      final token = await _storage.getAccessToken();
      final response = await _client
          .get(
            Uri.parse(ApiEndpoints.appointmentStats),
            headers: await _jsonHeaders(token: token),
          )
          .timeout(const Duration(seconds: 15));

      return _handle(response);
    } catch (e) {
      return Left(_netError(e));
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  Future<Map<String, String>> _jsonHeaders({String? token}) async {
    final t = token ?? await _storage.getAccessToken();
    final headers = {'Content-Type': 'application/json'};
    if (t != null) headers['Authorization'] = 'Bearer $t';
    return headers;
  }

  Either<String, Map<String, dynamic>> _handle(http.Response res) {
    final body = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return Right(body as Map<String, dynamic>);
    }
    final detail = body['detail'];
    return Left(detail is String ? detail : 'Error ${res.statusCode}');
  }

  String _netError(dynamic e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('timeout')) return 'Request timed out.';
    if (msg.contains('socket') || msg.contains('connection')) {
      return 'No internet connection.';
    }
    return 'Network error. Please try again.';
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}