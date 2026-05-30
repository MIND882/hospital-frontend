import 'package:flutter/material.dart';

class NotificationPrefsScreen extends StatelessWidget {
  const NotificationPrefsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1F3A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1F3A),
        elevation: 0,
        title: const Text(
          'Notification Preferences',
          style: TextStyle(
            fontFamily: 'Sora',
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      body: const Center(
        child: Text(
          'Coming soon',
          style: TextStyle(
            fontFamily: 'Sora',
            color: Color(0xFF8BA3C0),
          ),
        ),
      ),
    );
  }
}