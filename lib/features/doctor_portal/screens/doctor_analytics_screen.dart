import 'package:flutter/material.dart';
import '../../../core/router/route_names.dart';
import 'doctor_dashboard_screen.dart';

class DoctorAnalyticsScreen extends StatefulWidget {
  const DoctorAnalyticsScreen({super.key});

  @override
  State<DoctorAnalyticsScreen> createState() => _DoctorAnalyticsScreenState();
}

class _DoctorAnalyticsScreenState extends State<DoctorAnalyticsScreen> {
  bool _isNavigating = false; // Prevent multiple navigations

  void _safeNavigateBack() {
    if (_isNavigating) return;
    _isNavigating = true;
    
    print('🟢 Attempting to go back...');
    
    // Try multiple methods in order
    if (Navigator.canPop(context)) {
      print('🟢 Popping...');
      Navigator.pop(context);
    } else {
      print('🔴 Cannot pop, using pushReplacement...');
      Navigator.pushReplacementNamed(context, RouteNames.doctorDashboard);
    }
    
    // Reset flag after navigation
    Future.delayed(const Duration(milliseconds: 500), () {
      _isNavigating = false;
    });
  }

  void _forceDashboard() {
    if (_isNavigating) return;
    _isNavigating = true;
    
    print('🟢 Forcing navigation to dashboard...');
    
    // Clear entire stack and go to dashboard
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const DoctorDashboardScreen()),
      (route) => false, // Remove all previous routes
    );
  }

  @override
  Widget build(BuildContext context) {
    print('🔵 Analytics Screen BUILD - Can pop: ${Navigator.canPop(context)}');
    print('🔵 Current route: ${ModalRoute.of(context)?.settings.name}');
    
    return WillPopScope(
      onWillPop: () async {
        _safeNavigateBack();
        return false; // Prevent default pop behavior
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0A1628),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: _safeNavigateBack,
          ),
          title: const Text(
            'Analytics',
            style: TextStyle(
              fontFamily: 'Sora',
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('📊', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 20),
              const Text(
                'Analytics Screen',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _safeNavigateBack,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
                child: const Text(
                  'BACK TO DASHBOARD',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _forceDashboard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B6B),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
                child: const Text(
                  'FORCE DASHBOARD',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

