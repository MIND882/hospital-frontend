class ApiEndpoints {
  ApiEndpoints._();

  // ── Base ──────────────────────────────────────────────────────────────────
  static const String baseUrl = 'http://192.168.0.145:8000';
  // static const String baseUrl = 'http://localhost:8000'; // iOS simulator
  // static const String baseUrl = 'https://api.medibook.in'; // Production

  // ── Version prefix ────────────────────────────────────────────────────────
  static const String _v1 = '$baseUrl/v1';

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String sendOtp       = '$_v1/api/auth/send-otp';
  static const String verifyOtp     = '$_v1/api/auth/verify-otp';
  static const String resendOtp     = '$_v1/api/auth/resend-otp';
  static const String completeProfile = '$_v1/api/auth/complete-profile';
  static const String refreshToken  = '$_v1/api/auth/refresh';
  static const String logout        = '$_v1/api/auth/logout';
  static const String me            = '$_v1/api/auth/me';

  // ── Dashboard ─────────────────────────────────────────────────────────────
  static const String dashboard      = '$_v1/api/dashboard';
  static const String dashboardStats = '$_v1/api/dashboard/stats';
  static const String notifications  = '$_v1/api/dashboard/notifications';

  // ── Appointments ──────────────────────────────────────────────────────────
  static const String searchDoctors      = '$_v1/api/appointments/search';
  static const String appointments       = '$_v1/api/appointments';
  static const String bookAppointment    = '$_v1/api/appointments/book';
  static const String cancelAppointment  = '$_v1/api/appointments/cancel';
  static const String myAppointments     = '$_v1/api/appointments/user/me';
  static const String appointmentStats   = '$_v1/api/appointments/stats';

  // ── Doctor Portal ─────────────────────────────────────────────────────────
  static const String doctorRegister            = '$_v1/api/doctor/register';
  static const String doctorLogin               = '$_v1/api/doctor/login';
  static const String doctorAppointments        = '$_v1/api/doctor/appointments';
  static const String doctorTodayAppointments   = '$_v1/api/doctor/appointments/today';
  static const String doctorUpcomingAppointments = '$_v1/api/doctor/appointments/upcoming';
  static const String doctorSchedule            = '$_v1/api/doctor/slots/my-schedule';
  static const String doctorCreateSlots         = '$_v1/api/doctor/slots/create-batch';
  static const String doctorBlockSlot           = '$_v1/api/doctor/slots/block';
  static const String doctorLeave               = '$_v1/api/doctor/leave/apply';
  static const String doctorAnalytics           = '$_v1/api/doctor/analytics/overview';
  static const String doctorWallet              = '$_v1/api/doctor/wallet';
  static const String doctorWithdraw            = '$_v1/api/doctor/wallet/withdraw';
  static const String doctorProfileUpdate       = '$_v1/api/doctor/profile/update';

  // ── Lab Tests ─────────────────────────────────────────────────────────────
  static const String searchLabTests  = '$_v1/api/lab-tests/search';
  static const String labTestDetails  = '$_v1/api/lab-tests'; // + /{id}/details
  static const String labCart         = '$_v1/api/lab-tests/cart/view';
  static const String labBookingConfirm = '$_v1/api/lab-tests/booking/confirm';
  static const String myLabBookings   = '$_v1/api/lab-tests/user';

  // ── Pharmacy ──────────────────────────────────────────────────────────────
  static const String searchMedicines = '$_v1/api/pharmacy/medicines/search';
  static const String createOrder     = '$_v1/api/pharmacy/orders/create';
  static const String myOrders        = '$_v1/api/pharmacy/orders/user';

  // ── Payments ──────────────────────────────────────────────────────────────
  static const String createPaymentOrder = '$_v1/api/payments/create-order';
  static const String verifyPayment      = '$_v1/api/payments/verify';
  static const String paymentHistory     = '$_v1/api/payments/history';
  static const String paymentStatus      = '$_v1/api/payments/status';

  // ── Profile ───────────────────────────────────────────────────────────────
  static const String profile              = '$_v1/api/profile/me';
  static const String updateProfile        = '$_v1/api/profile/update';
  static const String addAddress           = '$_v1/api/profile/addresses';
  static const String familyMembers        = '$_v1/api/profile/family-members';
  static const String insurance            = '$_v1/api/profile/insurance';
  static const String allergies            = '$_v1/api/profile/allergies';
  static const String uploadProfilePhoto   = '$_v1/api/profile/upload/profile-photo';
  static const String notificationPrefs    = '$_v1/api/profile/notification-preferences';
  static const String medicalHistory       = '$_v1/api/profile/medical-history';
  static const String activityLog          = '$_v1/api/profile/activity-log';
  static const String requestAccountDeletion = '$_v1/api/profile/request-account-deletion';
  static const String cancelAccountDeletion = '$_v1/api/profile/cancel-account-deletion';

  // ── Upload ────────────────────────────────────────────────────────────────
  static const String uploadPrescription = '$_v1/api/upload/prescription';
  static const String uploadReport       = '$_v1/api/upload/report';
  static const String myFiles            = '$_v1/api/upload/files';

  // ── Emergency ─────────────────────────────────────────────────────────────
  static const String emergencyRequest   = '$_v1/api/emergency/request';
  static const String nearbyHospitals    = '$_v1/api/emergency/nearby/hospitals';

  // ── Helpers ───────────────────────────────────────────────────────────────
  static String appointmentDetail(String id) => '$_v1/api/appointments/$id';
  static String doctorSlots(int doctorId) => '$_v1/api/appointments/doctors/$doctorId/slots';
  static String completeAppointment(String id) => '$_v1/api/doctor/appointments/$id/complete';
  static String trackLabBooking(String id) => '$_v1/api/lab-tests/booking/$id/track';
  static String trackOrder(String id) => '$_v1/api/pharmacy/orders/$id/track';
}
