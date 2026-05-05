import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/doctor_repository.dart';
import '../../../core/storage/secure_storage.dart';

part 'doctor_state.dart';

class DoctorCubit extends Cubit<DoctorState> {
  final DoctorRepository _repo;
  final SecureStorage _storage;

  // In-memory profile cache for current session
  DoctorProfile? _currentProfile;
  DoctorProfile? get currentProfile => _currentProfile;

  DoctorCubit({required DoctorRepository repo, required SecureStorage storage})
      : _repo = repo,
        _storage = storage,
        super(DoctorInitial());

  // ─── Registration ─────────────────────────────────────────────────────────

  Future<void> register({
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
    emit(DoctorLoading());
    try {
      final result = await _repo.register(
        fullName: fullName,
        email: email,
        password: password,
        specialties: specialties,
        qualification: qualification,
        experienceYears: experienceYears,
        consultationFee: consultationFee,
        medicalLicenseNumber: medicalLicenseNumber,
        workingDays: workingDays,
        workingHoursStart: workingHoursStart,
        workingHoursEnd: workingHoursEnd,
        clinicId: clinicId,
        clinicName: clinicName,
        clinicAddress: clinicAddress,
        clinicPhone: clinicPhone,
        locationLat: locationLat,
        locationLng: locationLng,
        emergencyAvailable: emergencyAvailable,
        acceptsInsurance: acceptsInsurance,
      );
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) => emit(DoctorRegistered(data)),
      );
    } catch (_) {
      emit(DoctorError('Registration failed. Please try again.'));
    }
  }

  // ─── Login ────────────────────────────────────────────────────────────────

  Future<void> login({String? email, String? phone, required String password}) async {
    emit(DoctorLoading());
    try {
      final result = await _repo.login(email: email, phone: phone, password: password);
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) async {
          final token = data['token'] as String;
          final profile = DoctorProfile.fromJson(data['doctor'] as Map<String, dynamic>);
          _currentProfile = profile;
          await _storage.saveDoctorToken(token);
          await _storage.saveDoctorId(profile.doctorId.toString());
          emit(DoctorLoggedIn(token: token, profile: profile));
        },
      );
    } catch (_) {
      emit(DoctorError('Login failed. Please try again.'));
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  Future<void> logout() async {
    _currentProfile = null;
    await _storage.clearDoctorSession();
    emit(DoctorLoggedOut());
  }

  // ─── Load Dashboard (today + analytics + wallet in parallel) ─────────────

  Future<void> loadDashboard() async {
    emit(DoctorLoading());
    try {
      final results = await Future.wait([
        _repo.getTodayAppointments(),
        _repo.getAnalytics(),
        _repo.getWallet(),
      ]);

      final todayResult = results[0];
      final analyticsResult = results[1];
      final walletResult = results[2];

      String? error;
      List<TodayAppointment> today = [];
      DoctorAnalytics? analytics;
      DoctorWallet? wallet;

      todayResult.fold((e) => error = e,
          (d) => today = (d['appointments'] as List? ?? [])
              .map((a) => TodayAppointment.fromJson(a))
              .toList());

      analyticsResult.fold((e) => error ??= e,
          (d) => analytics = DoctorAnalytics.fromJson(d));

      walletResult.fold((e) => error ??= e,
          (d) => wallet = DoctorWallet.fromJson(d));

      if (analytics != null && wallet != null) {
        emit(DoctorDashboardLoaded(
          analytics: analytics!,
          todayAppointments: today,
          wallet: wallet!,
        ));
      } else {
        emit(DoctorError(error ?? 'Failed to load dashboard.'));
      }
    } catch (_) {
      emit(DoctorError('Failed to load dashboard.'));
    }
  }

  // ─── Today Appointments ───────────────────────────────────────────────────

  Future<void> loadTodayAppointments() async {
    emit(DoctorLoading());
    try {
      final result = await _repo.getTodayAppointments();
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) => emit(TodayAppointmentsLoaded(
          appointments: (data['appointments'] as List? ?? [])
              .map((a) => TodayAppointment.fromJson(a))
              .toList(),
          date: data['date'] ?? '',
        )),
      );
    } catch (_) {
      emit(DoctorError('Failed to load today\'s appointments.'));
    }
  }

  // ─── Upcoming Appointments ────────────────────────────────────────────────

  Future<void> loadUpcomingAppointments({int days = 7}) async {
    emit(DoctorLoading());
    try {
      final result = await _repo.getUpcomingAppointments(days: days);
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) {
          final rawMap = data['appointments_by_date'] as Map<String, dynamic>? ?? {};
          final grouped = rawMap.map((date, list) => MapEntry(
                date,
                (list as List).map((a) => TodayAppointment.fromJson(a)).toList(),
              ));
          emit(UpcomingAppointmentsLoaded(
            groupedByDate: grouped,
            total: data['total'] ?? 0,
          ));
        },
      );
    } catch (_) {
      emit(DoctorError('Failed to load upcoming appointments.'));
    }
  }

  // ─── Schedule ─────────────────────────────────────────────────────────────

  Future<void> loadSchedule({DateTime? startDate, DateTime? endDate}) async {
    emit(DoctorLoading());
    try {
      final result = await _repo.getSchedule(startDate: startDate, endDate: endDate);
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) {
          final days = (data['schedule'] as List? ?? [])
              .map((d) => ScheduleDay.fromJson(d))
              .toList();
          emit(ScheduleLoaded(
            days: days,
            dateRange: data['date_range'] ?? '',
          ));
        },
      );
    } catch (_) {
      emit(DoctorError('Failed to load schedule.'));
    }
  }

  Future<void> createSlotsBatch({
    required DateTime startDate,
    required DateTime endDate,
    required List<Map<String, String>> timeSlots,
    required List<String> days,
    List<DateTime> skipDates = const [],
  }) async {
    emit(DoctorLoading());
    try {
      final result = await _repo.createSlotsBatch(
        startDate: startDate,
        endDate: endDate,
        timeSlots: timeSlots,
        days: days,
        skipDates: skipDates,
      );
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) => emit(SlotsCreated(
          slotsCreated: data['slots_created'] ?? 0,
          dateRange: data['date_range'] ?? '',
        )),
      );
    } catch (_) {
      emit(DoctorError('Failed to create slots.'));
    }
  }

  Future<void> blockSlot(int slotId, {bool block = true, String? reason}) async {
    try {
      final result = await _repo.blockSlot(slotId, block: block, reason: reason);
      result.fold(
        (error) => emit(DoctorError(error)),
        (_) => emit(SlotBlocked()),
      );
    } catch (_) {
      emit(DoctorError('Failed to update slot.'));
    }
  }

  // ─── Leave ────────────────────────────────────────────────────────────────

  Future<void> applyLeave({
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    emit(DoctorLoading());
    try {
      final result = await _repo.applyLeave(
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      );
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) => emit(LeaveApplied(
          slotsBlocked: data['slots_blocked'] ?? 0,
          patientsNotified: data['patients_notified'] ?? 0,
        )),
      );
    } catch (_) {
      emit(DoctorError('Failed to apply leave.'));
    }
  }

  // ─── Analytics ────────────────────────────────────────────────────────────

  Future<void> loadAnalytics({int? month, int? year}) async {
    emit(DoctorLoading());
    try {
      final result = await _repo.getAnalytics(month: month, year: year);
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) => emit(AnalyticsLoaded(DoctorAnalytics.fromJson(data))),
      );
    } catch (_) {
      emit(DoctorError('Failed to load analytics.'));
    }
  }

  // ─── Wallet ───────────────────────────────────────────────────────────────

  Future<void> loadWallet() async {
    emit(DoctorLoading());
    try {
      final result = await _repo.getWallet();
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) => emit(WalletLoaded(DoctorWallet.fromJson(data))),
      );
    } catch (_) {
      emit(DoctorError('Failed to load wallet.'));
    }
  }

  Future<void> withdraw({
    required int amount,
    required String bankAccount,
    required String ifscCode,
  }) async {
    emit(DoctorLoading());
    try {
      final result = await _repo.withdraw(
        amount: amount,
        bankAccount: bankAccount,
        ifscCode: ifscCode,
      );
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) => emit(WithdrawalSubmitted(
          amount: amount,
          newBalance: data['new_balance'] ?? 0,
        )),
      );
    } catch (_) {
      emit(DoctorError('Withdrawal failed. Please try again.'));
    }
  }

  // ─── Complete Appointment ─────────────────────────────────────────────────

  Future<void> completeAppointment({
    required String appointmentId,
    String? diagnosis,
    Map<String, dynamic>? prescription,
    bool followUpRequired = false,
  }) async {
    emit(DoctorLoading());
    try {
      final result = await _repo.completeAppointment(
        appointmentId: appointmentId,
        diagnosis: diagnosis,
        prescription: prescription,
        followUpRequired: followUpRequired,
      );
      result.fold(
        (error) => emit(DoctorError(error)),
        (data) => emit(AppointmentCompleted(
          appointmentId: appointmentId,
          feeCredited: data['fee_credited'] ?? 0,
        )),
      );
    } catch (_) {
      emit(DoctorError('Failed to complete appointment.'));
    }
  }

  // ─── Update Profile ───────────────────────────────────────────────────────

  Future<void> updateProfile({
    int? consultationFee,
    List<String>? specialties,
    String? bio,
    bool? isAvailable,
  }) async {
    emit(DoctorLoading());
    try {
      final result = await _repo.updateProfile(
        consultationFee: consultationFee,
        specialties: specialties,
        bio: bio,
        isAvailable: isAvailable,
      );
      result.fold(
        (error) => emit(DoctorError(error)),
        (_) => emit(DoctorProfileUpdated()),
      );
    } catch (_) {
      emit(DoctorError('Failed to update profile.'));
    }
  }
}