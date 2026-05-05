part of 'doctor_cubit.dart';

abstract class DoctorState {}

class DoctorInitial extends DoctorState {}
class DoctorLoading extends DoctorState {}

// ── Auth ──────────────────────────────────────────────────────────────────────
class DoctorRegistered extends DoctorState {
  final Map<String, dynamic> data;
  DoctorRegistered(this.data);
}

class DoctorLoggedIn extends DoctorState {
  final String token;
  final DoctorProfile profile;
  DoctorLoggedIn({required this.token, required this.profile});
}

class DoctorLoggedOut extends DoctorState {}

// ── Dashboard / Today ─────────────────────────────────────────────────────────
class DoctorDashboardLoaded extends DoctorState {
  final DoctorAnalytics analytics;
  final List<TodayAppointment> todayAppointments;
  final DoctorWallet wallet;
  DoctorDashboardLoaded({
    required this.analytics,
    required this.todayAppointments,
    required this.wallet,
  });
}

class TodayAppointmentsLoaded extends DoctorState {
  final List<TodayAppointment> appointments;
  final String date;
  TodayAppointmentsLoaded({required this.appointments, required this.date});
}

class UpcomingAppointmentsLoaded extends DoctorState {
  final Map<String, List<TodayAppointment>> groupedByDate;
  final int total;
  UpcomingAppointmentsLoaded({required this.groupedByDate, required this.total});
}

// ── Schedule ──────────────────────────────────────────────────────────────────
class ScheduleLoaded extends DoctorState {
  final List<ScheduleDay> days;
  final String dateRange;
  ScheduleLoaded({required this.days, required this.dateRange});
}

class SlotsCreated extends DoctorState {
  final int slotsCreated;
  final String dateRange;
  SlotsCreated({required this.slotsCreated, required this.dateRange});
}

class SlotBlocked extends DoctorState {}

// ── Leave ─────────────────────────────────────────────────────────────────────
class LeaveApplied extends DoctorState {
  final int slotsBlocked;
  final int patientsNotified;
  LeaveApplied({required this.slotsBlocked, required this.patientsNotified});
}

// ── Analytics ─────────────────────────────────────────────────────────────────
class AnalyticsLoaded extends DoctorState {
  final DoctorAnalytics analytics;
  AnalyticsLoaded(this.analytics);
}

// ── Wallet ────────────────────────────────────────────────────────────────────
class WalletLoaded extends DoctorState {
  final DoctorWallet wallet;
  WalletLoaded(this.wallet);
}

class WithdrawalSubmitted extends DoctorState {
  final int amount;
  final int newBalance;
  WithdrawalSubmitted({required this.amount, required this.newBalance});
}

// ── Appointment Complete ──────────────────────────────────────────────────────
class AppointmentCompleted extends DoctorState {
  final String appointmentId;
  final int feeCredited;
  AppointmentCompleted({required this.appointmentId, required this.feeCredited});
}

// ── Profile Update ────────────────────────────────────────────────────────────
class DoctorProfileUpdated extends DoctorState {}

class DoctorError extends DoctorState {
  final String message;
  DoctorError(this.message);
}

// ═══════════════════════════════════════════════════════════════════════════════
// DATA MODELS — matching FastAPI responses exactly
// ═══════════════════════════════════════════════════════════════════════════════

class DoctorProfile {
  final int doctorId;
  final int userId;
  final String name;
  final String clinicId;
  final List<String> specialties;
  final bool isVerified;
  final bool isAvailable;
  final String verificationStatus;

  const DoctorProfile({
    required this.doctorId,
    required this.userId,
    required this.name,
    required this.clinicId,
    required this.specialties,
    required this.isVerified,
    required this.isAvailable,
    required this.verificationStatus,
  });

  factory DoctorProfile.fromJson(Map<String, dynamic> j) => DoctorProfile(
        doctorId: j['doctor_id'] ?? 0,
        userId: j['user_id'] ?? 0,
        name: j['name'] ?? '',
        clinicId: j['clinic_id']?.toString() ?? '',
        specialties: List<String>.from(j['specialties'] ?? []),
        isVerified: j['is_verified'] ?? false,
        isAvailable: j['is_available'] ?? true,
        verificationStatus: j['verification_status'] ?? 'pending',
      );
}

class TodayAppointment {
  final String id;
  final String time;
  final String patientName;
  final String patientPhone;
  final int? patientAge;
  final String? reason;
  final List<String> symptoms;
  final String consultationType;
  final bool isEmergency;

  const TodayAppointment({
    required this.id,
    required this.time,
    required this.patientName,
    required this.patientPhone,
    this.patientAge,
    this.reason,
    required this.symptoms,
    required this.consultationType,
    required this.isEmergency,
  });

  factory TodayAppointment.fromJson(Map<String, dynamic> j) => TodayAppointment(
        id: j['id']?.toString() ?? '',
        time: j['time'] ?? '',
        patientName: j['patient_name'] ?? '',
        patientPhone: j['patient_phone'] ?? '',
        patientAge: j['patient_age'],
        reason: j['reason'],
        symptoms: List<String>.from(j['symptoms'] ?? []),
        consultationType: j['consultation_type'] ?? 'in-person',
        isEmergency: j['is_emergency'] ?? false,
      );
}

class ScheduleSlot {
  final int slotId;
  final String time;
  final String status; // available / booked / blocked
  final String? patientName;
  final String? patientPhone;
  final String? appointmentId;
  final String? reason;

  const ScheduleSlot({
    required this.slotId,
    required this.time,
    required this.status,
    this.patientName,
    this.patientPhone,
    this.appointmentId,
    this.reason,
  });

  factory ScheduleSlot.fromJson(Map<String, dynamic> j) => ScheduleSlot(
        slotId: j['slot_id'] ?? 0,
        time: j['time'] ?? '',
        status: j['status'] ?? 'available',
        patientName: j['patient_name'],
        patientPhone: j['patient_phone'],
        appointmentId: j['appointment_id']?.toString(),
        reason: j['reason'],
      );

  bool get isAvailable => status == 'available';
  bool get isBooked => status == 'booked';
  bool get isBlocked => status == 'blocked';
}

class ScheduleDay {
  final String date;
  final String day;
  final List<ScheduleSlot> slots;

  const ScheduleDay({
    required this.date,
    required this.day,
    required this.slots,
  });

  int get totalSlots => slots.length;
  int get bookedCount => slots.where((s) => s.isBooked).length;
  int get availableCount => slots.where((s) => s.isAvailable).length;

  factory ScheduleDay.fromJson(Map<String, dynamic> j) => ScheduleDay(
        date: j['date'] ?? '',
        day: j['day'] ?? '',
        slots: (j['slots'] as List? ?? [])
            .map((s) => ScheduleSlot.fromJson(s))
            .toList(),
      );
}

class DoctorAnalytics {
  final String period;
  final int totalAppointments;
  final int completed;
  final int cancelled;
  final int noShow;
  final int earningsThisMonth;
  final double averageRating;
  final int totalConsultationsLifetime;
  final int walletBalance;

  const DoctorAnalytics({
    required this.period,
    required this.totalAppointments,
    required this.completed,
    required this.cancelled,
    required this.noShow,
    required this.earningsThisMonth,
    required this.averageRating,
    required this.totalConsultationsLifetime,
    required this.walletBalance,
  });

  double get completionRate =>
      totalAppointments == 0 ? 0 : (completed / totalAppointments) * 100;

  factory DoctorAnalytics.fromJson(Map<String, dynamic> j) => DoctorAnalytics(
        period: j['period'] ?? '',
        totalAppointments: j['total_appointments'] ?? 0,
        completed: j['completed'] ?? 0,
        cancelled: j['cancelled'] ?? 0,
        noShow: j['no_show'] ?? 0,
        earningsThisMonth: j['earnings_this_month'] ?? 0,
        averageRating: (j['average_rating'] ?? 0).toDouble(),
        totalConsultationsLifetime: j['total_consultations_lifetime'] ?? 0,
        walletBalance: j['wallet_balance'] ?? 0,
      );
}

class WalletTransaction {
  final String type;
  final int amount;
  final String description;
  final String date;
  final int balanceAfter;

  const WalletTransaction({
    required this.type,
    required this.amount,
    required this.description,
    required this.date,
    required this.balanceAfter,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> j) => WalletTransaction(
        type: j['type'] ?? '',
        amount: j['amount'] ?? 0,
        description: j['description'] ?? '',
        date: j['date'] ?? '',
        balanceAfter: j['balance_after'] ?? 0,
      );
}

class DoctorWallet {
  final int currentBalance;
  final int totalEarned;
  final int totalWithdrawn;
  final int pendingWithdrawal;
  final bool canWithdraw;
  final List<WalletTransaction> recentTransactions;

  const DoctorWallet({
    required this.currentBalance,
    required this.totalEarned,
    required this.totalWithdrawn,
    required this.pendingWithdrawal,
    required this.canWithdraw,
    required this.recentTransactions,
  });

  factory DoctorWallet.fromJson(Map<String, dynamic> j) => DoctorWallet(
        currentBalance: j['current_balance'] ?? 0,
        totalEarned: j['total_earned'] ?? 0,
        totalWithdrawn: j['total_withdrawn'] ?? 0,
        pendingWithdrawal: j['pending_withdrawal'] ?? 0,
        canWithdraw: j['can_withdraw'] ?? false,
        recentTransactions: (j['recent_transactions'] as List? ?? [])
            .map((t) => WalletTransaction.fromJson(t))
            .toList(),
      );
}