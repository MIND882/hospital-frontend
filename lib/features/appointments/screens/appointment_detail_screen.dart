import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/appointment_cubit.dart';
import '../bloc/appointment_state.dart';
import '../widgets/qr_display_widget.dart';
import '../../../core/router/route_names.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final String appointmentId;
  const AppointmentDetailScreen({super.key, required this.appointmentId});

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AppointmentCubit>().loadAppointmentDetail(widget.appointmentId);
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1F3A),
      body: BlocBuilder<AppointmentCubit, AppointmentState>(
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E3354),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Appointment Details',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Builder(builder: (context) {
                    if (state is AppointmentLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF00C6AE)),
                      );
                    }

                    if (state is AppointmentError) {
                      return Center(
                        child: Text(state.message,
                            style: const TextStyle(
                                fontFamily: 'Sora',
                                color: Color(0xFF8BA3C0))),
                      );
                    }

                    if (state is AppointmentDetailLoaded) {
                      final d = state.detail;
                      final apt = d.appointment;
                      final doc = d.doctor;
                      final clinic = d.clinic;
                      final patient = d.patient;
                      final status = apt['status']?.toString() ?? '';

                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // Status banner
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 20),
                              decoration: BoxDecoration(
                                color: _statusColor(status).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _statusColor(status).withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: _statusColor(status),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    status
                                        .replaceAll('_', ' ')
                                        .split(' ')
                                        .map((w) => w.isNotEmpty
                                            ? '${w[0].toUpperCase()}${w.substring(1)}'
                                            : w)
                                        .join(' '),
                                    style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: _statusColor(status),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),

                            // QR for confirmed
                            if (status == 'confirmed') ...[
                              QrDisplayWidget(data: d.id),
                              const SizedBox(height: 20),
                            ],

                            // Doctor card
                            _InfoSection(
                              title: 'Doctor',
                              rows: [
                                _InfoRow('Name', 'Dr. ${doc['name'] ?? ''}'),
                                _InfoRow('Specialty', doc['specialty']?.toString() ?? ''),
                                _InfoRow('Experience',
                                    '${doc['experience_years'] ?? 0} years'),
                                _InfoRow('Rating',
                                    '⭐ ${(doc['rating'] ?? 0).toString()}'),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // Clinic
                            _InfoSection(
                              title: 'Clinic',
                              rows: [
                                _InfoRow('Name', clinic['name']?.toString() ?? ''),
                                _InfoRow(
                                    'Address', clinic['address']?.toString() ?? ''),
                                _InfoRow('Phone', clinic['phone']?.toString() ?? ''),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // Appointment
                            _InfoSection(
                              title: 'Appointment',
                              rows: [
                                _InfoRow('Date', apt['date']?.toString() ?? ''),
                                _InfoRow('Time', apt['time']?.toString() ?? ''),
                                _InfoRow('Type',
                                    apt['consultation_type']?.toString() ?? ''),
                                _InfoRow('Fee',
                                    '₹${apt['consultation_fee'] ?? 0}'),
                                if (apt['reason'] != null)
                                  _InfoRow('Reason', apt['reason'].toString()),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // Patient
                            _InfoSection(
                              title: 'Patient',
                              rows: [
                                _InfoRow('Name', patient['name']?.toString() ?? ''),
                                _InfoRow('Age',
                                    '${patient['age'] ?? '-'} years'),
                                _InfoRow('Gender',
                                    patient['gender']?.toString() ?? '-'),
                              ],
                            ),

                            const SizedBox(height: 20),

                            // Cancel / Reschedule CTAs
                            if (d.canCancel) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => Navigator.pushNamed(
                                        context,
                                        RouteNames.reschedule,
                                        arguments: {
                                          'appointmentId': d.id,
                                          'doctorId': doc['id'] ?? 0,
                                        },
                                      ),
                                      child: Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF6C63FF)
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: const Color(0xFF6C63FF)
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: const Center(
                                          child: Text(
                                            'Reschedule',
                                            style: TextStyle(
                                              fontFamily: 'Sora',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF6C63FF),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        context
                                            .read<AppointmentCubit>()
                                            .cancelAppointment(d.id);
                                        Navigator.pop(context);
                                      },
                                      child: Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFF6B6B)
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: const Color(0xFFFF6B6B)
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: const Center(
                                          child: Text(
                                            'Cancel',
                                            style: TextStyle(
                                              fontFamily: 'Sora',
                                              fontSize: 13,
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
                              const SizedBox(height: 20),
                            ],
                          ],
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<_InfoRow> rows;
  const _InfoSection({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF152A45),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF00C6AE),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              rows[i],
            ],
          ],
        ),
      );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 12,
                  color: Color(0xFF8BA3C0))),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white),
              maxLines: 2,
            ),
          ),
        ],
      );
}