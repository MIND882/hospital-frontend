import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/appointment_cubit.dart';
import '../bloc/appointment_state.dart';
import '../widgets/slot_chip.dart';
import '../../../core/router/route_names.dart';

class DoctorDetailScreen extends StatefulWidget {
  final DoctorResult doctor;
  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _timeFilter;
  SlotModel? _selectedSlot;

  @override
  void initState() {
    super.initState();
    _fetchSlots();
  }

  void _fetchSlots() {
    context.read<AppointmentCubit>().getDoctorSlots(
          doctorId: widget.doctor.id,
          date: _selectedDate,
          timePreference: _timeFilter,
        );
    setState(() => _selectedSlot = null);
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00C6AE),
            surface: Color(0xFF152A45),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _fetchSlots();
    }
  }

  String _formatDate(DateTime d) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month]}';
  }

  void _proceedToBooking() {
    if (_selectedSlot == null) return;
    Navigator.pushNamed(
      context,
      RouteNames.bookingSummary,
      arguments: {
        'doctor': widget.doctor,
        'slot': _selectedSlot,
        'date': _selectedDate,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doctor;
    return Scaffold(
      backgroundColor: const Color(0xFF0B1F3A),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────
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
                    'Doctor Profile',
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Doctor profile card ────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF152A45),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00C6AE),
                                      Color(0xFF0097A7)
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Center(
                                  child: Text(
                                    doc.name.isNotEmpty
                                        ? doc.name[0].toUpperCase()
                                        : 'D',
                                    style: const TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Dr. ${doc.name}',
                                      style: const TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      doc.specialty,
                                      style: const TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 13,
                                        color: Color(0xFF00C6AE),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${doc.experienceYears} years experience',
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

                          const SizedBox(height: 18),

                          // Stats row
                          Row(
                            children: [
                              _StatPill(
                                label: '⭐ ${doc.rating.toStringAsFixed(1)}',
                                sub: '${doc.totalReviews} reviews',
                                color: const Color(0xFFFFAA00),
                              ),
                              const SizedBox(width: 10),
                              _StatPill(
                                label:
                                    '📍 ${doc.distanceKm} km',
                                sub: 'from you',
                                color: const Color(0xFF6C63FF),
                              ),
                              const SizedBox(width: 10),
                              _StatPill(
                                label: '₹${doc.consultationFee}',
                                sub: 'per visit',
                                color: const Color(0xFF00C6AE),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Clinic info
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E3354),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.local_hospital_outlined,
                                    color: Color(0xFF8BA3C0), size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doc.clinicName,
                                        style: const TextStyle(
                                          fontFamily: 'Sora',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        doc.clinicAddress,
                                        style: const TextStyle(
                                          fontFamily: 'Sora',
                                          fontSize: 11,
                                          color: Color(0xFF8BA3C0),
                                        ),
                                        maxLines: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Slot Selection ─────────────────────────────────────
                    const Text(
                      'Select Date & Slot',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Date selector (horizontal days)
                    SizedBox(
                      height: 68,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 14,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 8),
                        itemBuilder: (ctx, i) {
                          final day = DateTime.now()
                              .add(Duration(days: i + 1));
                          final isSelected =
                              _selectedDate.year == day.year &&
                                  _selectedDate.month == day.month &&
                                  _selectedDate.day == day.day;
                          const weekDays = [
                            'Mon', 'Tue', 'Wed', 'Thu',
                            'Fri', 'Sat', 'Sun'
                          ];
                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedDate = day);
                              _fetchSlots();
                            },
                            child: AnimatedContainer(
                              duration:
                                  const Duration(milliseconds: 200),
                              width: 54,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF00C6AE)
                                    : const Color(0xFF152A45),
                                borderRadius:
                                    BorderRadius.circular(14),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    weekDays[day.weekday - 1],
                                    style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 10,
                                      color: isSelected
                                          ? Colors.white70
                                          : const Color(0xFF8BA3C0),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${day.day}',
                                    style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Time filter chips
                    Row(
                      children: [
                        for (final t in [
                          null,
                          'morning',
                          'afternoon',
                          'evening'
                        ])
                          GestureDetector(
                            onTap: () {
                              setState(() => _timeFilter = t);
                              _fetchSlots();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _timeFilter == t
                                    ? const Color(0xFF00C6AE)
                                        .withValues(alpha: 0.15)
                                    : const Color(0xFF152A45),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _timeFilter == t
                                      ? const Color(0xFF00C6AE)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Text(
                                t == null
                                    ? 'All'
                                    : t[0].toUpperCase() +
                                        t.substring(1),
                                style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _timeFilter == t
                                      ? const Color(0xFF00C6AE)
                                      : const Color(0xFF8BA3C0),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Slots
                    BlocBuilder<AppointmentCubit, AppointmentState>(
                      builder: (context, state) {
                        if (state is AppointmentLoading) {
                          return const Center(
                            child: Padding(
                              padding:
                                  EdgeInsets.symmetric(vertical: 32),
                              child: CircularProgressIndicator(
                                  color: Color(0xFF00C6AE)),
                            ),
                          );
                        }

                        if (state is SlotsLoaded) {
                          if (state.slots.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: const Color(0xFF152A45),
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                              child: const Center(
                                child: Column(
                                  children: [
                                    Text('📅',
                                        style: TextStyle(
                                            fontSize: 36)),
                                    SizedBox(height: 10),
                                    Text(
                                      'No slots available for this date',
                                      style: TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 13,
                                        color: Color(0xFF8BA3C0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: state.slots
                                .map((slot) => SlotChip(
                                      slot: slot,
                                      isSelected:
                                          _selectedSlot?.id == slot.id,
                                      onTap: () => setState(
                                          () => _selectedSlot = slot),
                                    ))
                                .toList(),
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),

            // ── Book CTA ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: const BoxDecoration(
                color: Color(0xFF0B1F3A),
                border: Border(
                  top: BorderSide(color: Color(0xFF1E3354)),
                ),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹${doc.consultationFee}',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF00C6AE),
                        ),
                      ),
                      Text(
                        _selectedSlot != null
                            ? '${_formatDate(_selectedDate)} · ${_selectedSlot!.display}'
                            : 'Select a slot',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 11,
                          color: Color(0xFF8BA3C0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _selectedSlot != null ? 1.0 : 0.5,
                      child: GestureDetector(
                        onTap: _selectedSlot != null
                            ? _proceedToBooking
                            : null,
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C6AE),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: _selectedSlot != null
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF00C6AE)
                                          .withValues(alpha: 0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ]
                                : [],
                          ),
                          child: const Center(
                            child: Text(
                              'Continue to Book',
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String sub;
  final Color color;
  const _StatPill(
      {required this.label, required this.sub, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: color)),
              Text(sub,
                  style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 10,
                      color: Color(0xFF8BA3C0))),
            ],
          ),
        ),
      );
}