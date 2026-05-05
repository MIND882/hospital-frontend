import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/router/app_router_doctor.dart';
import 'core/router/route_names.dart';
import 'core/storage/secure_storage.dart';
import 'data/repositories/doctor_repository.dart';
import 'features/doctor_portal/bloc/doctor_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MediBookDoctorApp());
}

class MediBookDoctorApp extends StatelessWidget {
  const MediBookDoctorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final secureStorage = SecureStorage();
    final doctorRepo = DoctorRepository(storage: secureStorage);

    return BlocProvider<DoctorCubit>(
      create: (_) => DoctorCubit(repo: doctorRepo, storage: secureStorage),
      child: MaterialApp(
        title: 'MediBook Doctor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Sora',
          scaffoldBackgroundColor: const Color(0xFF0A1628),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF6C63FF),
            surface: Color(0xFF152238),
          ),
        ),
        initialRoute: RouteNames.doctorLogin,
        onGenerateRoute: AppRouterDoctor.onGenerateRoute,
      ),
    );
  }
}