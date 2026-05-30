import 'package:flutter/material.dart';
import '../bloc/appointment_state.dart';

class AppointmentTile extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback onTap;
  final VoidCallback? onCancel;

  const AppointmentTile({
    super.key,
    required this.appointment,
    required this.onTap,
    this.onCancel,
  });

  Color get _statusColor {
    switch (appointment.status.toLowerCase()) {
      case 'confirmed':
        return const Color(0xFF00C6AE);
      case 'completed':
        return const Color(0xFF6C63FF);
      case 'cancelled':
        return const Color(0xFFFF6B6B);
      case 'payment_pending':
        return const Color(0xFFFFAA00);
      default:
        return const Color(0xFF8BA3C0);
    }
  }

  String get _statusLabel {
    switch (appointment.status.toLowerCase()) {
      case 'payment_pending':
        return 'Pay Now';
      default:
        return appointment.status
            .replaceAll('_', ' ')
            .split(' ')
            .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : w)
            .join(' ');
    }
  }

  String get _formattedDate {
    try {
      final parts = appointment.date.split('-');
      if (parts.length == 3) {
        const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        final m = int.tryParse(parts[1]) ?? 0;
        return '${parts[2]} ${months[m]}, ${parts[0]}';
      }
    } catch (_) {}
    return appointment.date;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF152A45),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _statusColor.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Doctor avatar
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        appointment.doctorName.isNotEmpty
                            ? appointment.doctorName[0].toUpperCase()
                            : 'D',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _statusColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. ${appointment.doctorName}',
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          appointment.doctorSpecialty,
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 12,
                            color: Color(0xFF8BA3C0),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _statusLabel,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Container(
              height: 1,
              color: const Color(0xFF1E3354),
              margin: const EdgeInsets.symmetric(horizontal: 16),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Date
                  const Icon(Icons.calendar_today_outlined,
                      size: 13, color: Color(0xFF8BA3C0)),
                  const SizedBox(width: 5),
                  Text(
                    _formattedDate,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      color: Color(0xFF8BA3C0),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Time
                  const Icon(Icons.access_time_rounded,
                      size: 13, color: Color(0xFF8BA3C0)),
                  const SizedBox(width: 5),
                  Text(
                    appointment.time,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      color: Color(0xFF8BA3C0),
                    ),
                  ),
                  const Spacer(),
                  // Fee
                  Text(
                    '₹${appointment.consultationFee}',
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF00C6AE),
                    ),
                  ),
                ],
              ),
            ),

            // Cancel button (if eligible)
            if (appointment.canCancel && onCancel != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: GestureDetector(
                  onTap: onCancel,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFFF6B6B).withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'Cancel Appointment',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFF6B6B),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}