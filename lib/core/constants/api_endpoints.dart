class ApiEndpoints {
  ApiEndpoints._();

  // ── Base ──────────────────────────────────────────────────────────────────
  // Change this to your deployed server URL for production
  static const String baseUrl = 'http://192.168.0.145:8000';// Android emulator
  // static const String baseUrl = 'http://localhost:8000'; // iOS simulator
  // static const String baseUrl = 'https://api.medibook.in'; // Production

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String sendOtp = '$baseUrl/api/auth/send-otp';
  static const String verifyOtp = '$baseUrl/api/auth/verify-otp';
  static const String resendOtp = '$baseUrl/api/auth/resend-otp';
  static const String completeProfile = '$baseUrl/api/auth/complete-profile';
  static const String refreshToken = '$baseUrl/api/auth/refresh';
  static const String logout = '$baseUrl/api/auth/logout';
  static const String me = '$baseUrl/api/auth/me';

   // ── Dashboard ─────────────────────────────────────────────────────────────
  static const String dashboard = '$baseUrl/api/dashboard';
  static const String dashboardStats = '$baseUrl/api/dashboard/stats';
  static const String notifications = '$baseUrl/api/dashboard/notifications';
 

  // ── Appointments ──────────────────────────────────────────────────────────
 // Appointments
  static const String appointments = '$baseUrl/api/appointments';
  static const String searchDoctors = '$baseUrl/api/appointments/search';
  static const String bookAppointment = '$baseUrl/api/appointments/book';
  static const String cancelAppointment = '$baseUrl/api/appointments/cancel';
  static const String appointmentStats = '$baseUrl/api/appointments/stats';
  

   // ── Doctor Portal ──────────────────────────────────────────────────────────
  static const String doctorRegister = '$baseUrl/api/doctor/register';
  static const String doctorLogin = '$baseUrl/api/doctor/login';
  static const String doctorTodayAppointments = '$baseUrl/api/doctor/appointments/today';
  static const String doctorUpcomingAppointments = '$baseUrl/api/doctor/appointments/upcoming';
  static const String doctorAppointments = '$baseUrl/api/doctor/appointments';
  static const String doctorSchedule = '$baseUrl/api/doctor/slots/my-schedule';
  static const String doctorCreateSlots = '$baseUrl/api/doctor/slots/create-batch';
  static const String doctorBlockSlot = '$baseUrl/api/doctor/slots/block';
  static const String doctorLeave = '$baseUrl/api/doctor/leave/apply';
  static const String doctorAnalytics = '$baseUrl/api/doctor/analytics/overview';
  static const String doctorWallet = '$baseUrl/api/doctor/wallet';
  static const String doctorWithdraw = '$baseUrl/api/doctor/wallet/withdraw';
  static const String doctorProfileUpdate = '$baseUrl/api/doctor/profile/update';

  
  // ── Lab Tests ─────────────────────────────────────────────────────────────
  static const String labTests = '$baseUrl/api/lab/tests';
  static const String labBookings = '$baseUrl/api/lab/bookings';

  // ── Pharmacy ──────────────────────────────────────────────────────────────
  static const String medicines = '$baseUrl/api/pharmacy/medicines';
  static const String orders = '$baseUrl/api/pharmacy/orders';

  // ── Payments ──────────────────────────────────────────────────────────────
  static const String payments = '$baseUrl/api/payments';
  static const String wallet = '$baseUrl/api/payments/wallet';
}