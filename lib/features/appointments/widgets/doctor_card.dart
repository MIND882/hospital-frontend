import 'package:flutter/material.dart';
import '../bloc/appointment_state.dart';

class DoctorCard extends StatelessWidget {
  final DoctorResult doctor;
  final VoidCallback onTap;

  const DoctorCard({super.key, required this.doctor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF152A45),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: doctor.availableToday
                ? const Color(0xFF00C6AE).withValues(alpha: 0.3)
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00C6AE), Color(0xFF0097A7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      doctor.name.isNotEmpty ? doctor.name[0].toUpperCase() : 'D',
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Doctor info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Dr. ${doctor.name}',
                              style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (doctor.availableToday)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00C6AE).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Today',
                                style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF00C6AE),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${doctor.specialty} · ${doctor.experienceYears}yr exp',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          color: Color(0xFF8BA3C0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            const Divider(color: Color(0xFF1E3354), height: 1),
            const SizedBox(height: 14),

            // Stats row
            Row(
              children: [
                _Stat(
                  icon: Icons.star_rounded,
                  iconColor: const Color(0xFFFFAA00),
                  label: '${doctor.rating.toStringAsFixed(1)} (${doctor.totalReviews})',
                ),
                const SizedBox(width: 16),
                _Stat(
                  icon: Icons.location_on_outlined,
                  iconColor: const Color(0xFF6C63FF),
                  label: '${doctor.distanceKm} km away',
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${doctor.consultationFee}',
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF00C6AE),
                      ),
                    ),
                    const Text(
                      'per visit',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 10,
                        color: Color(0xFF4A6580),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            if (doctor.nextSlot != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded,
                      size: 13, color: Color(0xFF8BA3C0)),
                  const SizedBox(width: 5),
                  Text(
                    'Next: ${doctor.nextSlot}',
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      color: Color(0xFF8BA3C0),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    doctor.clinicName,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      color: Color(0xFF4A6580),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  const _Stat(
      {required this.icon, required this.iconColor, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 12,
              color: Color(0xFF8BA3C0),
            ),
          ),
        ],
      );
}