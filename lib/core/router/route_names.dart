class RouteNames {
  RouteNames._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String phoneLogin = '/login';
  static const String otp = '/otp';
  static const String completeProfile = '/complete-profile';
  static const String home = '/home';
  static const String notifications = '/notifications';

  // Appointments
  static const String doctorList = '/doctors';
  static const String doctorSearch = '/doctors/search';
  static const String doctorDetail = '/doctors/detail';
  static const String slotSelection = '/appointments/slots';
  static const String bookingSummary = '/appointments/summary';
  static const String bookingConfirmation = '/appointments/confirmation';
  static const String myAppointments = '/appointments/my';
  static const String appointmentDetail = '/appointments/detail';
  static const String reschedule = '/appointments/reschedule';


   // ── Doctor Portal ──────────────────────────────────────────────────────────
  static const String doctorLogin = '/doctor/login';
  static const String doctorRegister = '/doctor/register';
  static const String doctorDashboard = '/doctor/dashboard';
  static const String doctorToday = '/doctor/today';
  static const String doctorUpcoming = '/doctor/upcoming';
  static const String doctorSchedule = '/doctor/schedule';
  static const String doctorLeave = '/doctor/leave';
  static const String doctorAnalytics = '/doctor/analytics';
  static const String doctorWallet = '/doctor/wallet';
  static const String doctorApptDetail = '/doctor/appointment/detail';

  // Lab
  static const String labHome = '/lab';
  static const String testSearch = '/lab/search';
  static const String testDetail = '/lab/test';
  static const String labCart = '/lab/cart';
  static const String labBookingForm = '/lab/book';
  static const String labConfirmation = '/lab/confirmation';
  static const String myLabBookings = '/lab/my-bookings';
  static const String labTracking = '/lab/tracking';

  // Pharmacy
  static const String pharmacyHome = '/pharmacy';
  static const String medicineSearch = '/pharmacy/search';
  static const String medicineDetail = '/pharmacy/medicine';
  static const String medicineCart = '/pharmacy/cart';
  static const String orderSummary = '/pharmacy/order-summary';
  static const String orderConfirmation = '/pharmacy/confirmation';
  static const String myOrders = '/pharmacy/my-orders';
  static const String orderTracking = '/pharmacy/tracking';
  static const String uploadPrescription = '/pharmacy/prescription';

  // Payments
  static const String payment = '/payment';
  static const String paymentSuccess = '/payment/success';
  static const String paymentFailure = '/payment/failure';
  static const String paymentHistory = '/payment/history';

  // Profile
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String addresses = '/profile/addresses';
  static const String addAddress = '/profile/addresses/add';
  static const String familyMembers = '/profile/family';
  static const String addFamilyMember = '/profile/family/add';
  static const String medicalHistory = '/profile/medical-history';
  static const String allergies = '/profile/allergies';
  static const String insurance = '/profile/insurance';
  static const String myFiles = '/profile/files';
  static const String activityLog = '/profile/activity';
  static const String notificationPrefs = '/profile/notifications';
}