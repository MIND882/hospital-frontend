import 'package:flutter/material.dart';

class QrDisplayWidget extends StatelessWidget {
  final String data; // ✅ ADD THIS

  const QrDisplayWidget({
    super.key,
    required this.data, // ✅ ADD THIS
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          'QR: $data', // ✅ USE THIS
          style: const TextStyle(color: Colors.black),
        ),
      ),
    );
  }
}