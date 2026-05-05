import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'core/router/app_router_patient.dart';
import 'core/router/route_names.dart';
import 'core/storage/secure_storage.dart';
import 'data/repositories/auth_repository.dart';
import 'features/auth/bloc/auth_cubit.dart';
import 'data/repositories/dashboard_repository.dart';
import 'features/dashboard/bloc/dashboard_cubit.dart';
import 'data/repositories/appointment_repository.dart';
import 'features/appointments/bloc/appointment_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await const FlutterSecureStorage().deleteAll();
  runApp(const MediBookPatientApp());
}

class MediBookPatientApp extends StatelessWidget {
  const MediBookPatientApp({super.key});

  @override
  Widget build(BuildContext context) {
    final secureStorage = SecureStorage();
    final authRepository = AuthRepository();
    final dashboardRepository = DashboardRepository(storage: secureStorage);
    final appointmentRepository = AppointmentRepository(storage: secureStorage);

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit(
            authRepository: authRepository,
            secureStorage: secureStorage,
          ),
        ),
        BlocProvider<DashboardCubit>(
          create: (_) => DashboardCubit(repo: dashboardRepository),
        ),
        BlocProvider<AppointmentCubit>(
          create: (_) => AppointmentCubit(repo: appointmentRepository),
        ),
      ],
      child: MaterialApp(
        title: 'MediBook',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Sora',
          scaffoldBackgroundColor: const Color(0xFF0B1F3A),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00C6AE),
            surface: Color(0xFF1E3354),
          ),
        ),
        initialRoute: RouteNames.splash,
        onGenerateRoute: AppRouterPatient.onGenerateRoute,
      ),
    );
  }
}