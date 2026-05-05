
abstract class AppointmentState {}

class AppointmentInitial extends AppointmentState {}

class AppointmentLoading extends AppointmentState {}

class DoctorsLoaded extends AppointmentState {
  final List<DoctorResult> doctors;
  final int total;
  final int page;
  final bool hasMore;
  DoctorsLoaded({
    required this.doctors,
    required this.total,
    required this.page,
    required this.hasMore,
  });
}

class SlotsLoaded extends AppointmentState {
  final int doctorId;
  final String doctorName;
  final String date;
  final List<SlotModel> slots;
  SlotsLoaded({
    required this.doctorId,
    required this.doctorName,
    required this.date,
    required this.slots,
  });
}

class BookingSuccess extends AppointmentState {
  final BookingResult result;
  BookingSuccess(this.result);
}

class PaymentRequired extends AppointmentState {
  final BookingResult result;
  PaymentRequired(this.result);
}

class MyAppointmentsLoaded extends AppointmentState {
  final List<AppointmentModel> appointments;
  final int total;
  MyAppointmentsLoaded({required this.appointments, required this.total});
}

class AppointmentDetailLoaded extends AppointmentState {
  final AppointmentDetail detail;
  AppointmentDetailLoaded(this.detail);
}

class AppointmentCancelled extends AppointmentState {
  final String appointmentId;
  AppointmentCancelled(this.appointmentId);
}

class AppointmentRescheduled extends AppointmentState {
  final String appointmentId;
  final String newDate;
  final String newTime;
  AppointmentRescheduled({
    required this.appointmentId,
    required this.newDate,
    required this.newTime,
  });
}

class AppointmentStatsLoaded extends AppointmentState {
  final AppointmentStats stats;
  AppointmentStatsLoaded(this.stats);
}

class AppointmentError extends AppointmentState {
  final String message;
  AppointmentError(this.message);
}

// ═══════════════════════════════════════════════════════════════════════════════
// DATA MODELS
// ═══════════════════════════════════════════════════════════════════════════════

class DoctorResult {
  final int id;
  final String name;
  final String specialty;
  final int experienceYears;
  final String clinicName;
  final String clinicAddress;
  final double distanceKm;
  final double rating;
  final int totalReviews;
  final int consultationFee;
  final List<String> insuranceAccepted;
  final String? nextSlot;
  final bool availableToday;
  final bool hasSlotsOnPreferredDate;

  const DoctorResult({
    required this.id,
    required this.name,
    required this.specialty,
    required this.experienceYears,
    required this.clinicName,
    required this.clinicAddress,
    required this.distanceKm,
    required this.rating,
    required this.totalReviews,
    required this.consultationFee,
    required this.insuranceAccepted,
    this.nextSlot,
    required this.availableToday,
    required this.hasSlotsOnPreferredDate,
  });

  factory DoctorResult.fromJson(Map<String, dynamic> j) => DoctorResult(
        id: j['id'] ?? 0,
        name: j['name'] ?? '',
        specialty: j['specialty'] ?? 'General',
        experienceYears: j['experience_years'] ?? 0,
        clinicName: j['clinic_name'] ?? '',
        clinicAddress: j['clinic_address'] ?? '',
        distanceKm: (j['distance_km'] ?? 0).toDouble(),
        rating: (j['rating'] ?? 0).toDouble(),
        totalReviews: j['total_reviews'] ?? 0,
        consultationFee: j['consultation_fee'] ?? 0,
        insuranceAccepted: List<String>.from(j['insurance_accepted'] ?? []),
        nextSlot: j['next_slot'],
        availableToday: j['available_today'] ?? false,
        hasSlotsOnPreferredDate: j['has_slots_on_preferred_date'] ?? false,
      );
}

class SlotModel {
  final int id;
  final String time;
  final String display;
  final String endTime;

  const SlotModel({
    required this.id,
    required this.time,
    required this.display,
    required this.endTime,
  });

  factory SlotModel.fromJson(Map<String, dynamic> j) => SlotModel(
        id: j['id'] ?? 0,
        time: j['time'] ?? '',
        display: j['display'] ?? '',
        endTime: j['end_time'] ?? '',
      );

  String get period {
    final parts = time.split(':');
    if (parts.isEmpty) return 'morning';
    final hour = int.tryParse(parts[0]) ?? 0;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}

class BookingResult {
  final String appointmentId;
  final String status;
  final Map<String, dynamic> details;
  final bool paymentRequired;
  final String? nextStep;
  final Map<String, dynamic>? paymentDetails;
  final Map<String, dynamic>? appointmentDetails;

  const BookingResult({
    required this.appointmentId,
    required this.status,
    required this.details,
    required this.paymentRequired,
    this.nextStep,
    this.paymentDetails,
    this.appointmentDetails,
  });

  factory BookingResult.fromJson(Map<String, dynamic> j) => BookingResult(
        appointmentId: j['appointment_id'] ?? '',
        status: j['status'] ?? '',
        details: Map<String, dynamic>.from(j['details'] ?? {}),
        paymentRequired: j['payment_required'] ?? false,
        nextStep: j['next_step'],
        paymentDetails: j['payment_details'] != null
            ? Map<String, dynamic>.from(j['payment_details'])
            : null,
        appointmentDetails: j['appointment_details'] != null
            ? Map<String, dynamic>.from(j['appointment_details'])
            : null,
      );
}

class AppointmentModel {
  final String id;
  final String doctorName;
  final String doctorSpecialty;
  final String clinicName;
  final String clinicAddress;
  final String date;
  final String time;
  final String status;
  final String? reason;
  final int consultationFee;
  final bool canCancel;
  final String createdAt;

  const AppointmentModel({
    required this.id,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.clinicName,
    required this.clinicAddress,
    required this.date,
    required this.time,
    required this.status,
    this.reason,
    required this.consultationFee,
    required this.canCancel,
    required this.createdAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> j) => AppointmentModel(
        id: j['id']?.toString() ?? '',
        doctorName: j['doctor_name'] ?? '',
        doctorSpecialty: j['doctor_specialty'] ?? '',
        clinicName: j['clinic_name'] ?? '',
        clinicAddress: j['clinic_address'] ?? '',
        date: j['date'] ?? '',
        time: j['time'] ?? '',
        status: j['status'] ?? '',
        reason: j['reason'],
        consultationFee: j['consultation_fee'] ?? 0,
        canCancel: j['can_cancel'] ?? false,
        createdAt: j['created_at'] ?? '',
      );
}

class AppointmentDetail {
  final String id;
  final Map<String, dynamic> patient;
  final Map<String, dynamic> doctor;
  final Map<String, dynamic> clinic;
  final Map<String, dynamic> appointment;
  final bool canCancel;
  final String createdAt;

  const AppointmentDetail({
    required this.id,
    required this.patient,
    required this.doctor,
    required this.clinic,
    required this.appointment,
    required this.canCancel,
    required this.createdAt,
  });

  factory AppointmentDetail.fromJson(Map<String, dynamic> j) => AppointmentDetail(
        id: j['id']?.toString() ?? '',
        patient: Map<String, dynamic>.from(j['patient'] ?? {}),
        doctor: Map<String, dynamic>.from(j['doctor'] ?? {}),
        clinic: Map<String, dynamic>.from(j['clinic'] ?? {}),
        appointment: Map<String, dynamic>.from(j['appointment'] ?? {}),
        canCancel: j['can_cancel'] ?? false,
        createdAt: j['created_at'] ?? '',
      );
}

class AppointmentStats {
  final int total;
  final int upcoming;
  final int completed;
  final int cancelled;

  const AppointmentStats({
    required this.total,
    required this.upcoming,
    required this.completed,
    required this.cancelled,
  });

  factory AppointmentStats.fromJson(Map<String, dynamic> j) => AppointmentStats(
        total: j['total_appointments'] ?? 0,
        upcoming: j['upcoming'] ?? 0,
        completed: j['completed'] ?? 0,
        cancelled: j['cancelled'] ?? 0,
      );
}

class SearchFilter {
  final String specialty;
  final DateTime preferredDate;
  final String? timePreference;
  final int budgetMin;
  final int budgetMax;
  final String sortBy;
  final String? insuranceProvider;
  final double? userLat;
  final double? userLng;
  final String location;

  const SearchFilter({
    required this.specialty,
    required this.preferredDate,
    this.timePreference,
    this.budgetMin = 0,
    this.budgetMax = 999999,
    this.sortBy = 'distance',
    this.insuranceProvider,
    this.userLat,
    this.userLng,
    this.location = '',
  });
}