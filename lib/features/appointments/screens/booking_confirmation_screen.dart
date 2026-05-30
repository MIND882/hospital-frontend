import 'package:flutter/material.dart';
import '../bloc/appointment_state.dart';
import '../widgets/qr_display_widget.dart';
import '../../../core/router/route_names.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final BookingResult result;
  const BookingConfirmationScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final apptDetails = result.appointmentDetails ?? result.details;
    final doctorName = apptDetails['doctor_name']?.toString() ?? '';
    final date = apptDetails['date']?.toString() ?? '';
    final time = apptDetails['time']?.toString() ?? '';
    final clinic = apptDetails['clinic_name']?.toString() ?? '';
    final fee = apptDetails['consultation_fee']?.toString() ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFF0B1F3A),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 24),

                    // ── Success animation ──────────────────────────────────
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C6AE).withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF00C6AE).withValues(alpha: 0.3),
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.check_rounded,
                          color: Color(0xFF00C6AE),
                          size: 52,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Booking Confirmed!',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your appointment has been successfully booked.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 14,
                        color: Color(0xFF8BA3C0),
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── QR Code ────────────────────────────────────────────
                    QrDisplayWidget(
                    data: result.appointmentId,
                    ),
                    const SizedBox(height: 28),

                    // ── Appointment details card ───────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF152A45),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          if (doctorName.isNotEmpty)
                            _DetailRow(
                                icon: '🩺',
                                label: 'Doctor',
                                value: 'Dr. $doctorName'),
                          if (clinic.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _DetailRow(
                                icon: '🏥', label: 'Clinic', value: clinic),
                          ],
                          if (date.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _DetailRow(
                                icon: '📅', label: 'Date', value: date),
                          ],
                          if (time.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _DetailRow(
                                icon: '⏰', label: 'Time', value: time),
                          ],
                          if (fee.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _DetailRow(
                                icon: '💰',
                                label: 'Fee',
                                value: '₹$fee'),
                          ],
                          const SizedBox(height: 12),
                          _DetailRow(
                            icon: '💳',
                            label: 'Payment',
                            value: result.paymentRequired
                                ? 'Online (Advance)'
                                : 'Pay at Clinic',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Notes ──────────────────────────────────────────────
                    const _NoteCard(),
                  ],
                ),
              ),
            ),

            // ── Bottom CTAs ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C6AE),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => Navigator.pushNamedAndRemoveUntil(
                            context,
                            RouteNames.home,
                            (_) => false,
                          ),
                          child: const Center(
                            child: Text(
                              'Go to Home',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        RouteNames.myAppointments,
                        (_) => false,
                      ),
                      child: const Text(
                        'View My Appointments',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF00C6AE),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  const _DetailRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                color: Color(0xFF8BA3C0)),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      );
}

class _NoteCard extends StatelessWidget {
  const _NoteCard();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFAA00).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFFFAA00).withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Text('💡', style: TextStyle(fontSize: 14)),
                SizedBox(width: 8),
                Text(
                  'Important Reminders',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFAA00),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final note in [
              'Arrive 15 minutes before your appointment',
              'Carry a valid ID proof',
              'Bring any previous medical records',
              'Cancellations allowed up to 2 hours before',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ',
                        style: TextStyle(
                            color: Color(0xFF8BA3C0), fontSize: 12)),
                    Expanded(
                      child: Text(
                        note,
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          color: Color(0xFF8BA3C0),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}