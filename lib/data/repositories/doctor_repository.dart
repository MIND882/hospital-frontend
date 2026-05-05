import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/api_endpoints.dart';
import '../../core/storage/secure_storage.dart';

class DoctorRepository {
  final http.Client _client;
  final SecureStorage _storage;

  DoctorRepository({http.Client? client, required SecureStorage storage})
      : _client = client ?? http.Client(),
        _storage = storage;

  // ─── POST /api/doctor/register ────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> register({
    required String fullName,
    required String email,
    required String password,
    required List<String> specialties,
    required String qualification,
    required int experienceYears,
    required int consultationFee,
    required String medicalLicenseNumber,
    required List<String> workingDays,
    required String workingHoursStart,
    required String workingHoursEnd,
    String? clinicId,
    String? clinicName,
    String? clinicAddress,
    String? clinicPhone,
    double? locationLat,
    double? locationLng,
    bool emergencyAvailable = false,
    List<String> acceptsInsurance = const [],
  }) async {
    try {
      final body = <String, dynamic>{
        'full_name': fullName,
        'email': email,
        'password': password,
        'specialties': specialties,
        'qualification': qualification,
        'experience_years': experienceYears,
        'consultation_fee': consultationFee,
        'medical_license_number': medicalLicenseNumber,
        'medical_council': 'Medical Council of India',
        'working_days': workingDays,
        'working_hours_start': workingHoursStart,
        'working_hours_end': workingHoursEnd,
        'emergency_available': emergencyAvailable,
        'accepts_insurance': acceptsInsurance,
      };
      if (clinicId != null) body['clinic_id'] = clinicId;
      if (clinicName != null) body['clinic_name'] = clinicName;
      if (clinicAddress != null) body['clinic_address'] = clinicAddress;
      if (clinicPhone != null) body['clinic_phone'] = clinicPhone;
      if (locationLat != null) body['location_lat'] = locationLat;
      if (locationLng != null) body['location_lng'] = locationLng;

      final response = await _client
          .post(Uri.parse(ApiEndpoints.doctorRegister),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(body))
          .timeout(const Duration(seconds: 30));

      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── POST /api/doctor/login ───────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> login({
    String? email,
    String? phone,
    required String password,
  }) async {
    try {
      final body = <String, dynamic>{'password': password};
      if (email != null) body['email'] = email;
      if (phone != null) body['phone'] = phone;

      final response = await _client
          .post(Uri.parse(ApiEndpoints.doctorLogin),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(body))
          .timeout(const Duration(seconds: 20));

      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── GET /api/doctor/appointments/today ──────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getTodayAppointments() async {
    try {
      final token = await _storage.getDoctorToken();
      final response = await _client
          .get(Uri.parse(ApiEndpoints.doctorTodayAppointments),
              headers: _auth(token))
          .timeout(const Duration(seconds: 15));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── GET /api/doctor/appointments/upcoming ────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getUpcomingAppointments(
      {int days = 7}) async {
    try {
      final token = await _storage.getDoctorToken();
      final uri = Uri.parse(ApiEndpoints.doctorUpcomingAppointments)
          .replace(queryParameters: {'days': days.toString()});
      final response = await _client
          .get(uri, headers: _auth(token))
          .timeout(const Duration(seconds: 15));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── POST /api/doctor/appointments/{id}/complete ──────────────────────────

  Future<Either<String, Map<String, dynamic>>> completeAppointment({
    required String appointmentId,
    String? diagnosis,
    Map<String, dynamic>? prescription,
    bool followUpRequired = false,
  }) async {
    try {
      final token = await _storage.getDoctorToken();
      final uri = Uri.parse(
              '${ApiEndpoints.doctorAppointments}/$appointmentId/complete')
          .replace(queryParameters: {
        if (diagnosis != null) 'diagnosis': diagnosis,
        'follow_up_required': followUpRequired.toString(),
      });

      final response = await _client
          .post(uri,
              headers: _authJson(token),
              body: prescription != null ? jsonEncode(prescription) : null)
          .timeout(const Duration(seconds: 20));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── GET /api/doctor/slots/my-schedule ───────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getSchedule(
      {DateTime? startDate, DateTime? endDate}) async {
    try {
      final token = await _storage.getDoctorToken();
      final params = <String, String>{};
      if (startDate != null) params['start_date'] = _fmtDate(startDate);
      if (endDate != null) params['end_date'] = _fmtDate(endDate);

      final uri = Uri.parse(ApiEndpoints.doctorSchedule)
          .replace(queryParameters: params);
      final response = await _client
          .get(uri, headers: _auth(token))
          .timeout(const Duration(seconds: 15));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── POST /api/doctor/slots/create-batch ─────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> createSlotsBatch({
    required DateTime startDate,
    required DateTime endDate,
    required List<Map<String, String>> timeSlots,
    required List<String> days,
    List<DateTime> skipDates = const [],
  }) async {
    try {
      final token = await _storage.getDoctorToken();
      final body = {
        'start_date': _fmtDate(startDate),
        'end_date': _fmtDate(endDate),
        'time_slots': timeSlots,
        'days': days,
        'skip_dates': skipDates.map(_fmtDate).toList(),
      };

      final response = await _client
          .post(Uri.parse(ApiEndpoints.doctorCreateSlots),
              headers: _authJson(token), body: jsonEncode(body))
          .timeout(const Duration(seconds: 30));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── PUT /api/doctor/slots/block ─────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> blockSlot(int slotId,
      {bool block = true, String? reason}) async {
    try {
      final token = await _storage.getDoctorToken();
      final body = <String, dynamic>{
        'slot_id': slotId,
        'is_blocked': block,
        if (reason != null) 'reason': reason,
      };

      final response = await _client
          .put(Uri.parse(ApiEndpoints.doctorBlockSlot),
              headers: _authJson(token), body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── POST /api/doctor/leave/apply ────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> applyLeave({
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    try {
      final token = await _storage.getDoctorToken();
      final body = {
        'start_date': _fmtDate(startDate),
        'end_date': _fmtDate(endDate),
        'reason': reason,
      };

      final response = await _client
          .post(Uri.parse(ApiEndpoints.doctorLeave),
              headers: _authJson(token), body: jsonEncode(body))
          .timeout(const Duration(seconds: 20));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── GET /api/doctor/analytics/overview ──────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getAnalytics(
      {int? month, int? year}) async {
    try {
      final token = await _storage.getDoctorToken();
      final params = <String, String>{};
      if (month != null) params['month'] = month.toString();
      if (year != null) params['year'] = year.toString();

      final uri = Uri.parse(ApiEndpoints.doctorAnalytics)
          .replace(queryParameters: params);
      final response = await _client
          .get(uri, headers: _auth(token))
          .timeout(const Duration(seconds: 15));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── GET /api/doctor/wallet ───────────────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> getWallet() async {
    try {
      final token = await _storage.getDoctorToken();
      final response = await _client
          .get(Uri.parse(ApiEndpoints.doctorWallet), headers: _auth(token))
          .timeout(const Duration(seconds: 15));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── POST /api/doctor/wallet/withdraw ────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> withdraw({
    required int amount,
    required String bankAccount,
    required String ifscCode,
  }) async {
    try {
      final token = await _storage.getDoctorToken();
      final body = {
        'amount': amount,
        'bank_account': bankAccount,
        'ifsc_code': ifscCode,
      };

      final response = await _client
          .post(Uri.parse(ApiEndpoints.doctorWithdraw),
              headers: _authJson(token), body: jsonEncode(body))
          .timeout(const Duration(seconds: 20));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── PUT /api/doctor/profile/update ──────────────────────────────────────

  Future<Either<String, Map<String, dynamic>>> updateProfile({
    int? consultationFee,
    List<String>? specialties,
    String? bio,
    bool? isAvailable,
  }) async {
    try {
      final token = await _storage.getDoctorToken();
      final body = <String, dynamic>{};
      if (consultationFee != null) body['consultation_fee'] = consultationFee;
      if (specialties != null) body['specialties'] = specialties;
      if (bio != null) body['bio'] = bio;
      if (isAvailable != null) body['is_available'] = isAvailable;

      final response = await _client
          .put(Uri.parse(ApiEndpoints.doctorProfileUpdate),
              headers: _authJson(token), body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      return _handle(response);
    } catch (e) {
      return Left(_netErr(e));
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  Map<String, String> _auth(String? token) => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Map<String, String> _authJson(String? token) => _auth(token);

  Either<String, Map<String, dynamic>> _handle(http.Response res) {
    final body = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return Right(body as Map<String, dynamic>);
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

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}