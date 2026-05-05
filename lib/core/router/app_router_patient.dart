import 'package:flutter/material.dart';
import '../router/route_names.dart';

// ── Auth Screens ─────────────────────────────────────────
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/phone_login_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/complete_profile_screen.dart';

// ── Dashboard Screens ────────────────────────────────────
import '../../features/dashboard/screens/home_screen.dart';
import '../../features/dashboard/screens/notifications_screen.dart';

// ── Appointments Screens ─────────────────────────────────
import '../../features/appointments/bloc/appointment_state.dart';
import '../../features/appointments/screens/doctor_search_screen.dart';
import '../../features/appointments/screens/doctor_detail_screen.dart';
import '../../features/appointments/screens/booking_summary_screen.dart';
import '../../features/appointments/screens/booking_confirmation_screen.dart';
import '../../features/appointments/screens/my_appointments_screen.dart';
import '../../features/appointments/screens/appointment_detail_screen.dart';
import '../../features/appointments/screens/reschedule_screen.dart';

//  ZERO doctor_portal imports — yahi tha asli problem/

class AppRouterPatient {
  AppRouterPatient._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      // ── Auth ────────────────────────────────────────────────────────────────
      case RouteNames.splash:
        return _route(const SplashScreen());

      case RouteNames.onboarding:
        return _route(const OnboardingScreen());

      case RouteNames.phoneLogin:
        return _route(const PhoneLoginScreen());

      case RouteNames.otp:
        final args = settings.arguments as Map<String, dynamic>;
        return _route(OtpScreen(
          phone: args['phone'] as String,
          isNewUser: args['isNewUser'] as bool? ?? false,
          expiresInSeconds: args['expiresInSeconds'] as int? ?? 300,
          channels: Map<String, bool>.from(args['channels'] ?? {}),
        ));

      case RouteNames.completeProfile:
        final args = settings.arguments as Map<String, dynamic>;
        return _route(CompleteProfileScreen(phone: args['phone'] as String));

      // ── Dashboard ───────────────────────────────────────────────────────────
      case RouteNames.home:
        return _route(const HomeScreen());

      case RouteNames.notifications:
        return _route(const NotificationsScreen());

      // ── Appointments ────────────────────────────────────────────────────────
      case RouteNames.doctorSearch:
        return _route(const DoctorSearchScreen());

      case RouteNames.doctorDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return _route(DoctorDetailScreen(
          doctor: args['doctor'] as DoctorResult,
        ));

      case RouteNames.bookingSummary:
        final args = settings.arguments as Map<String, dynamic>;
        return _route(BookingSummaryScreen(
          doctor: args['doctor'] as DoctorResult,
          slot: args['slot'] as SlotModel,
          date: args['date'] as DateTime,
        ));

      case RouteNames.bookingConfirmation:
        final args = settings.arguments as Map<String, dynamic>;
        return _route(BookingConfirmationScreen(
          result: args['result'] as BookingResult,
        ));

      case RouteNames.myAppointments:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        // Try to get userId from args, fallback to 0 (screen will fetch from storage)
        return _route(MyAppointmentsScreen(
          userId: args['userId'] as int? ?? 0,
        ));

      case RouteNames.appointmentDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return _route(AppointmentDetailScreen(
          appointmentId: args['appointmentId'] as String,
        ));

      case RouteNames.reschedule:
        final args = settings.arguments as Map<String, dynamic>;
        return _route(RescheduleScreen(
          appointmentId: args['appointmentId'] as String,
          doctorId: args['doctorId'] as int,
        ));

      // ── Fallback ────────────────────────────────────────────────────────────
      default:
        return _route(_NotFoundScreen(name: settings.name ?? 'Unknown'));
    }
  }

  static MaterialPageRoute _route(Widget page) =>
      MaterialPageRoute(builder: (_) => page);
}

class _NotFoundScreen extends StatelessWidget {
  final String name;
  const _NotFoundScreen({required this.name});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0B1F3A),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🔍', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                'Route not found: $name',
                style: const TextStyle(
                    fontFamily: 'Sora', color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
      );
}
