import 'package:flutter/material.dart';
import '../router/route_names.dart';

// ── Doctor screens ONLY ────────────────────────────────────────────────────────
import '../../features/doctor_portal/screens/doctor_login_screen.dart';
import '../../features/doctor_portal/screens/doctor_register_screen.dart';
import '../../features/doctor_portal/screens/doctor_dashboard_screen.dart';
import '../../features/doctor_portal/screens/doctor_today_screen.dart';
import '../../features/doctor_portal/screens/doctor_portal_screens.dart' hide DoctorAnalyticsScreen;
import '../../features/doctor_portal/screens/doctor_analytics_screen.dart';

// ❌ ZERO patient screen imports

class AppRouterDoctor {
  AppRouterDoctor._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {

      // ── Doctor Auth ─────────────────────────────────────────────────────────
      case RouteNames.doctorLogin:
        return _route(const DoctorLoginScreen());

      case RouteNames.doctorRegister:
        return _route(const DoctorRegisterScreen());

      // ── Doctor Dashboard ────────────────────────────────────────────────────
      case RouteNames.doctorDashboard:
        return _route(const DoctorDashboardScreen());

      case RouteNames.doctorToday:
        return _route(const DoctorTodayScreen());

      case RouteNames.doctorUpcoming:
        return _route(const DoctorUpcomingScreen());

      case RouteNames.doctorSchedule:
        return _route(const DoctorScheduleScreen());

      case RouteNames.doctorLeave:
        return _route(const DoctorLeaveScreen());

      case RouteNames.doctorAnalytics:
        return _route(const DoctorAnalyticsScreen());

      case RouteNames.doctorWallet:
        return _route(const DoctorWalletScreen());

      case RouteNames.doctorApptDetail:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _route(DoctorApptDetailScreen(
          appointmentId: args['appointmentId']?.toString() ?? '',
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
        backgroundColor: const Color(0xFF0A1628),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🔍', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                'Route not found: $name',
                style: const TextStyle(
                    fontFamily: 'Sora',
                    color: Colors.white,
                    fontSize: 14),
              ),
            ],
          ),
        ),
      );
}