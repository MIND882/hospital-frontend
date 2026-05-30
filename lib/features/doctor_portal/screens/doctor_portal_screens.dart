// ════════════════════════════════════════════════════════════════════════════
// DOCTOR SCHEDULE SCREEN
// ════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/doctor_cubit.dart';

// ─── Schedule Screen ──────────────────────────────────────────────────────────

class DoctorScheduleScreen extends StatefulWidget {
  const DoctorScheduleScreen({super.key});
  @override
  State<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends State<DoctorScheduleScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().loadSchedule();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: SafeArea(
        child: Column(
          children: [
            _DoctorHeader(
              title: 'My Schedule',
              onBack: () => Navigator.pop(context),
              trailing: GestureDetector(
                onTap: () => _showAddSlotsSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
                  ),
                  child: const Text('+ Add Slots',
                      style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6C63FF))),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocConsumer<DoctorCubit, DoctorState>(
                listener: (context, state) {
                  if (state is SlotsCreated) {
                    _showSnack(context,
                        '✅ ${state.slotsCreated} slots created!');
                    context.read<DoctorCubit>().loadSchedule();
                  } else if (state is SlotBlocked) {
                    context.read<DoctorCubit>().loadSchedule();
                  } else if (state is DoctorError) {
                    _showSnack(context, state.message, isError: true);
                  }
                },
                builder: (context, state) {
                  if (state is DoctorLoading) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF6C63FF)));
                  }
                  if (state is ScheduleLoaded) {
                    if (state.days.isEmpty) {
                      return _EmptySchedule(
                          onAdd: () => _showAddSlotsSheet(context));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: state.days.length,
                      itemBuilder: (ctx, i) =>
                          _ScheduleDayCard(day: state.days[i]),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSlotsSheet(BuildContext context) {
    final startCtrl = TextEditingController(
        text: DateTime.now()
            .toIso8601String()
            .split('T')
            .first);
    final endCtrl = TextEditingController(
        text: DateTime.now()
            .add(const Duration(days: 30))
            .toIso8601String()
            .split('T')
            .first);
    final selectedDays = <String>['monday', 'tuesday', 'wednesday', 'thursday', 'friday'];
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const dayVals = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    final defaultSlots = [
      {'start': '09:00', 'end': '09:30'},
      {'start': '09:30', 'end': '10:00'},
      {'start': '10:00', 'end': '10:30'},
      {'start': '10:30', 'end': '11:00'},
      {'start': '14:00', 'end': '14:30'},
      {'start': '14:30', 'end': '15:00'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF152238),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: const Color(0xFF2D4A6E),
                          borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              const Text('Create Slots',
                  style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Start Date',
                            style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 12,
                                color: Color(0xFF7B8FA8))),
                        const SizedBox(height: 6),
                        Container(
                          height: 44,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                              color: const Color(0xFF1E3354),
                              borderRadius: BorderRadius.circular(10)),
                          child: TextField(
                            controller: startCtrl,
                            style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 13,
                                color: Colors.white),
                            decoration: const InputDecoration(
                                border: InputBorder.none),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('End Date',
                            style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 12,
                                color: Color(0xFF7B8FA8))),
                        const SizedBox(height: 6),
                        Container(
                          height: 44,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                              color: const Color(0xFF1E3354),
                              borderRadius: BorderRadius.circular(10)),
                          child: TextField(
                            controller: endCtrl,
                            style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 13,
                                color: Colors.white),
                            decoration: const InputDecoration(
                                border: InputBorder.none),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Working Days',
                  style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      color: Color(0xFF7B8FA8))),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  final sel = selectedDays.contains(dayVals[i]);
                  return GestureDetector(
                    onTap: () => setModal(() {
                      sel
                          ? selectedDays.remove(dayVals[i])
                          : selectedDays.add(dayVals[i]);
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                          color: sel
                              ? const Color(0xFF6C63FF)
                              : const Color(0xFF1E3354),
                          borderRadius: BorderRadius.circular(8)),
                      child: Center(
                          child: Text(dayLabels[i],
                              style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: sel
                                      ? Colors.white
                                      : const Color(0xFF7B8FA8)))),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Text(
                'Default time slots (${defaultSlots.length} per day)',
                style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 12,
                    color: Color(0xFF7B8FA8)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [
                        Color(0xFF6C63FF),
                        Color(0xFF9C95FF),
                      ]),
                      borderRadius: BorderRadius.circular(14)),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.pop(ctx);
                        try {
                          final start = DateTime.parse(startCtrl.text);
                          final end = DateTime.parse(endCtrl.text);
                          context.read<DoctorCubit>().createSlotsBatch(
                                startDate: start,
                                endDate: end,
                                timeSlots: defaultSlots,
                                days: List<String>.from(selectedDays),
                              );
                        } catch (_) {
                          _showSnack(context, 'Invalid dates',
                              isError: true);
                        }
                      },
                      child: const Center(
                          child: Text('Create Slots',
                              style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white))),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleDayCard extends StatelessWidget {
  final ScheduleDay day;
  const _ScheduleDayCard({required this.day});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
            color: const Color(0xFF152238),
            borderRadius: BorderRadius.circular(18)),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(day.day,
                      style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  const SizedBox(width: 8),
                  Text(day.date,
                      style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          color: Color(0xFF7B8FA8))),
                  const Spacer(),
                  _StatPill('${day.bookedCount} booked',
                      const Color(0xFF00C6AE)),
                  const SizedBox(width: 6),
                  _StatPill('${day.availableCount} free',
                      const Color(0xFF6C63FF)),
                ],
              ),
            ),
            const Divider(color: Color(0xFF1E3354), height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: day.slots.map((s) => _SlotPill(slot: s)).toList(),
              ),
            ),
          ],
        ),
      );
}

class _SlotPill extends StatelessWidget {
  final ScheduleSlot slot;
  const _SlotPill({required this.slot});

  Color get _color {
    if (slot.isBooked) return const Color(0xFF00C6AE);
    if (slot.isBlocked) return const Color(0xFFFF6B6B);
    return const Color(0xFF2D4A6E);
  }

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: _color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _color.withValues(alpha: 0.3))),
        child: Text(
          slot.time.split(' - ').first,
          style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: slot.isAvailable
                  ? const Color(0xFF7B8FA8)
                  : _color),
        ),
      );
}

class _StatPill extends StatelessWidget {
  final String text;
  final Color color;
  const _StatPill(this.text, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8)),
        child: Text(text,
            style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color)),
      );
}

class _EmptySchedule extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptySchedule({required this.onAdd});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📅', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            const Text('No slots created yet',
                style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
            const SizedBox(height: 8),
            const Text('Create time slots so patients can book.',
                style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13,
                    color: Color(0xFF7B8FA8))),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF),
                    borderRadius: BorderRadius.circular(14)),
                child: const Text('Create Slots',
                    style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      );
}

// ─── Upcoming Screen ──────────────────────────────────────────────────────────

class DoctorUpcomingScreen extends StatefulWidget {
  const DoctorUpcomingScreen({super.key});
  @override
  State<DoctorUpcomingScreen> createState() => _DoctorUpcomingScreenState();
}

class _DoctorUpcomingScreenState extends State<DoctorUpcomingScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().loadUpcomingAppointments();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: SafeArea(
          child: Column(children: [
            _DoctorHeader(
                title: 'Upcoming Appointments',
                onBack: () => Navigator.pop(context)),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<DoctorCubit, DoctorState>(
                builder: (context, state) {
                  if (state is DoctorLoading) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF6C63FF)));
                  }
                  if (state is UpcomingAppointmentsLoaded) {
                    if (state.groupedByDate.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('📭', style: TextStyle(fontSize: 52)),
                            SizedBox(height: 14),
                            Text('No upcoming appointments',
                                style: TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 15,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      );
                    }
                    final dates = state.groupedByDate.keys.toList()..sort();
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: dates.length,
                      itemBuilder: (ctx, i) {
                        final date = dates[i];
                        final apts = state.groupedByDate[date]!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(date,
                                  style: const TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF6C63FF))),
                            ),
                            ...apts.map((a) => Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                      color: const Color(0xFF152238),
                                      borderRadius:
                                          BorderRadius.circular(14)),
                                  child: Row(children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                          color: const Color(0xFF6C63FF)
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      child: Center(
                                          child: Text(
                                              a.patientName.isNotEmpty
                                                  ? a.patientName[0]
                                                      .toUpperCase()
                                                  : 'P',
                                              style: const TextStyle(
                                                  fontFamily: 'Sora',
                                                  fontSize: 16,
                                                  fontWeight:
                                                      FontWeight.w700,
                                                  color:
                                                      Color(0xFF6C63FF)))),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(a.patientName,
                                            style: const TextStyle(
                                                fontFamily: 'Sora',
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white)),
                                        if (a.reason != null)
                                          Text(a.reason!,
                                              style: const TextStyle(
                                                  fontFamily: 'Sora',
                                                  fontSize: 11,
                                                  color:
                                                      Color(0xFF7B8FA8)),
                                              maxLines: 1,
                                              overflow:
                                                  TextOverflow.ellipsis),
                                      ],
                                    )),
                                    Text(a.time,
                                        style: const TextStyle(
                                            fontFamily: 'Sora',
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF6C63FF))),
                                  ]),
                                )),
                          ],
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ]),
        ),
      );
}

// ─── Leave Screen ─────────────────────────────────────────────────────────────

class DoctorLeaveScreen extends StatefulWidget {
  const DoctorLeaveScreen({super.key});
  @override
  State<DoctorLeaveScreen> createState() => _DoctorLeaveScreenState();
}

class _DoctorLeaveScreenState extends State<DoctorLeaveScreen> {
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 3));
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
              primary: Color(0xFF6C63FF), surface: Color(0xFF152238)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) _endDate = _startDate;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  String _fmtDate(DateTime d) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DoctorCubit, DoctorState>(
      listener: (context, state) {
        if (state is LeaveApplied) {
          _showSnack(context,
              '✅ Leave applied. ${state.slotsBlocked} slots blocked, ${state.patientsNotified} patients notified.');
          Navigator.pop(context);
        } else if (state is DoctorError) {
          _showSnack(context, state.message, isError: true);
        }
      },
      builder: (context, state) {
        final loading = state is DoctorLoading;
        return Scaffold(
          backgroundColor: const Color(0xFF0A1628),
          body: SafeArea(
            child: Column(children: [
              _DoctorHeader(
                  title: 'Apply for Leave',
                  onBack: () => Navigator.pop(context)),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Warning banner
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B6B).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color:
                                  const Color(0xFFFF6B6B).withValues(alpha: 0.25)),
                        ),
                        child: const Row(children: [
                          Text('⚠️',
                              style: TextStyle(fontSize: 20)),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'All unbooked slots will be blocked. Patients with existing appointments will be notified.',
                              style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 12,
                                  color: Color(0xFFFF6B6B),
                                  height: 1.5),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 24),
                      const _DoctorLabel('Leave Period'),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pickDate(true),
                            child: _DateBox(
                                label: 'Start', value: _fmtDate(_startDate)),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('to',
                              style: TextStyle(
                                  fontFamily: 'Sora',
                                  color: Color(0xFF7B8FA8))),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pickDate(false),
                            child: _DateBox(
                                label: 'End', value: _fmtDate(_endDate)),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 24),
                      const _DoctorLabel('Reason for Leave'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                            color: const Color(0xFF152238),
                            borderRadius: BorderRadius.circular(14)),
                        child: TextField(
                          controller: _reasonCtrl,
                          maxLines: 4,
                          style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 14,
                              color: Colors.white),
                          decoration: const InputDecoration(
                            hintText:
                                'Personal reason, medical leave, vacation...',
                            hintStyle: TextStyle(
                                fontFamily: 'Sora',
                                color: Color(0xFF4A6280),
                                fontSize: 13),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: const Color(0xFFFF6B6B),
                        borderRadius: BorderRadius.circular(16)),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: loading || _reasonCtrl.text.isEmpty
                            ? null
                            : () {
                                context.read<DoctorCubit>().applyLeave(
                                      startDate: _startDate,
                                      endDate: _endDate,
                                      reason: _reasonCtrl.text.trim(),
                                    );
                              },
                        child: Center(
                          child: loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.5))
                              : const Text('Apply Leave',
                                  style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

// ─── Analytics Screen ─────────────────────────────────────────────────────────

class DoctorAnalyticsScreen extends StatefulWidget {
  const DoctorAnalyticsScreen({super.key});
  @override
  State<DoctorAnalyticsScreen> createState() => _DoctorAnalyticsScreenState();
}

class _DoctorAnalyticsScreenState extends State<DoctorAnalyticsScreen> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context.read<DoctorCubit>().loadAnalytics(
        month: _selectedMonth,
        year: _selectedYear,
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: SafeArea(
          child: Column(children: [
            _DoctorHeader(
                title: 'Analytics',
                onBack: () => Navigator.pop(context),
                trailing: _MonthYearPicker(
                  month: _selectedMonth,
                  year: _selectedYear,
                  onChanged: (m, y) {
                    setState(() {
                      _selectedMonth = m;
                      _selectedYear = y;
                    });
                    _load();
                  },
                )),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<DoctorCubit, DoctorState>(
                builder: (context, state) {
                  if (state is DoctorLoading) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF6C63FF)));
                  }
                  if (state is AnalyticsLoaded || state is DoctorDashboardLoaded) {
                    final a = state is AnalyticsLoaded
                        ? state.analytics
                        : (state as DoctorDashboardLoaded).analytics;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          // Earnings hero
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6C63FF), Color(0xFF4A42CC)],
                              ),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.period,
                                  style: const TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 13,
                                      color: Colors.white70),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '₹${a.earningsThisMonth}',
                                  style: const TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: -0.5),
                                ),
                                const Text('Earnings this month',
                                    style: TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 13,
                                        color: Colors.white60)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Stats grid
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.4,
                            children: [
                              _AnalyticCard(
                                  label: 'Total Appointments',
                                  value: '${a.totalAppointments}',
                                  color: const Color(0xFF6C63FF)),
                              _AnalyticCard(
                                  label: 'Completed',
                                  value: '${a.completed}',
                                  sub:
                                      '${a.completionRate.toStringAsFixed(0)}% rate',
                                  color: const Color(0xFF00C6AE)),
                              _AnalyticCard(
                                  label: 'Cancelled',
                                  value: '${a.cancelled}',
                                  color: const Color(0xFFFF6B6B)),
                              _AnalyticCard(
                                  label: 'Avg Rating',
                                  value: a.averageRating.toStringAsFixed(1),
                                  sub: '⭐ out of 5',
                                  color: const Color(0xFFFFAA00)),
                              _AnalyticCard(
                                  label: 'All Time',
                                  value:
                                      '${a.totalConsultationsLifetime}',
                                  sub: 'consultations',
                                  color: const Color(0xFF6C63FF)),
                              _AnalyticCard(
                                  label: 'Wallet',
                                  value: '₹${a.walletBalance}',
                                  sub: 'available',
                                  color: const Color(0xFF00C6AE)),
                            ],
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ]),
        ),
      );
}

class _AnalyticCard extends StatelessWidget {
  final String label, value;
  final String? sub;
  final Color color;
  const _AnalyticCard(
      {required this.label,
      required this.value,
      required this.color,
      this.sub});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: const Color(0xFF152238),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.15))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 11,
                    color: Color(0xFF7B8FA8))),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value,
                  style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: color)),
              if (sub != null)
                Text(sub!,
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 10,
                        color: Color(0xFF7B8FA8))),
            ]),
          ],
        ),
      );
}

// ─── Wallet Screen ────────────────────────────────────────────────────────────

class DoctorWalletScreen extends StatefulWidget {
  const DoctorWalletScreen({super.key});
  @override
  State<DoctorWalletScreen> createState() => _DoctorWalletScreenState();
}

class _DoctorWalletScreenState extends State<DoctorWalletScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().loadWallet();
  }

  void _showWithdrawSheet(int balance) {
    final amtCtrl = TextEditingController();
    final bankCtrl = TextEditingController();
    final ifscCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF152238),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: const Color(0xFF2D4A6E),
                        borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            const Text('Withdraw Earnings',
                style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            Text('Available: ₹$balance',
                style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13,
                    color: Color(0xFF7B8FA8))),
            const SizedBox(height: 16),
            const _DoctorLabel('Amount (min ₹500)'),
            const SizedBox(height: 8),
            _WithdrawField(
                ctrl: amtCtrl,
                hint: '500',
                icon: Icons.currency_rupee_rounded,
                keyboardType: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly]),
            const SizedBox(height: 12),
            const _DoctorLabel('Bank Account Number'),
            const SizedBox(height: 8),
            _WithdrawField(
                ctrl: bankCtrl,
                hint: 'XXXXXXXXXXXX',
                icon: Icons.account_balance_outlined),
            const SizedBox(height: 12),
            const _DoctorLabel('IFSC Code'),
            const SizedBox(height: 8),
            _WithdrawField(
                ctrl: ifscCtrl,
                hint: 'SBIN0001234',
                icon: Icons.tag_rounded),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: DecoratedBox(
                decoration: BoxDecoration(
                    color: const Color(0xFF00C6AE),
                    borderRadius: BorderRadius.circular(14)),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      final amt = int.tryParse(amtCtrl.text) ?? 0;
                      if (amt < 500) {
                        _showSnack(context, 'Minimum withdrawal is ₹500',
                            isError: true);
                        return;
                      }
                      Navigator.pop(ctx);
                      context.read<DoctorCubit>().withdraw(
                            amount: amt,
                            bankAccount: bankCtrl.text.trim(),
                            ifscCode: ifscCtrl.text.trim(),
                          );
                    },
                    child: const Center(
                        child: Text('Submit Withdrawal',
                            style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white))),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: SafeArea(
          child: BlocConsumer<DoctorCubit, DoctorState>(
            listener: (context, state) {
              if (state is WithdrawalSubmitted) {
                _showSnack(context,
                    '✅ Withdrawal request submitted for ₹${state.amount}');
                context.read<DoctorCubit>().loadWallet();
              } else if (state is DoctorError) {
                _showSnack(context, state.message, isError: true);
              }
            },
            builder: (context, state) {
              return Column(children: [
                _DoctorHeader(
                    title: 'My Wallet',
                    onBack: () => Navigator.pop(context)),
                const SizedBox(height: 16),
                Expanded(
                  child: Builder(builder: (context) {
                    if (state is DoctorLoading) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF6C63FF)));
                    }
                    if (state is WalletLoaded) {
                      final w = state.wallet;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            // Balance card
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF6C63FF),
                                    Color(0xFF4A42CC)
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [
                                  BoxShadow(
                                      color: const Color(0xFF6C63FF)
                                          .withValues(alpha: 0.35),
                                      blurRadius: 24,
                                      offset: const Offset(0, 10))
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text('Available Balance',
                                      style: TextStyle(
                                          fontFamily: 'Sora',
                                          fontSize: 13,
                                          color: Colors.white70)),
                                  const SizedBox(height: 8),
                                  Text('₹${w.currentBalance}',
                                      style: const TextStyle(
                                          fontFamily: 'Sora',
                                          fontSize: 36,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white)),
                                  const SizedBox(height: 16),
                                  Row(children: [
                                    _WalletStat('Total Earned',
                                        '₹${w.totalEarned}'),
                                    const SizedBox(width: 20),
                                    _WalletStat('Withdrawn',
                                        '₹${w.totalWithdrawn}'),
                                    if (w.pendingWithdrawal > 0) ...[
                                      const SizedBox(width: 20),
                                      _WalletStat('Pending',
                                          '₹${w.pendingWithdrawal}'),
                                    ],
                                  ]),
                                  const SizedBox(height: 16),
                                  GestureDetector(
                                    onTap: w.canWithdraw
                                        ? () => _showWithdrawSheet(
                                            w.currentBalance)
                                        : null,
                                    child: AnimatedOpacity(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      opacity: w.canWithdraw ? 1.0 : 0.45,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20, vertical: 12),
                                        decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        child: const Text(
                                            'Withdraw to Bank',
                                            style: TextStyle(
                                                fontFamily: 'Sora',
                                                fontSize: 13,
                                                fontWeight:
                                                    FontWeight.w700,
                                                color: Colors.white)),
                                      ),
                                    ),
                                  ),
                                  if (!w.canWithdraw)
                                    const Padding(
                                      padding: EdgeInsets.only(top: 6),
                                      child: Text(
                                          'Min ₹500 required to withdraw',
                                          style: TextStyle(
                                              fontFamily: 'Sora',
                                              fontSize: 11,
                                              color: Colors.white54)),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Transactions
                            if (w.recentTransactions.isNotEmpty) ...[
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text('Recent Transactions',
                                    style: TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white)),
                              ),
                              const SizedBox(height: 12),
                              ...w.recentTransactions
                                  .map((t) => _TxTile(tx: t)),
                            ],
                            const SizedBox(height: 40),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ),
              ]);
            },
          ),
        ),
      );
}

class _WalletStat extends StatelessWidget {
  final String label, value;
  const _WalletStat(this.label, this.value);
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 10,
                  color: Colors.white60)),
          Text(value,
              style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ],
      );
}

class _TxTile extends StatelessWidget {
  final WalletTransaction tx;
  const _TxTile({required this.tx});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: const Color(0xFF152238),
            borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (tx.type == 'credit'
                      ? const Color(0xFF00C6AE)
                      : const Color(0xFFFF6B6B))
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(
                tx.type == 'credit'
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: tx.type == 'credit'
                    ? const Color(0xFF00C6AE)
                    : const Color(0xFFFF6B6B),
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.description,
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(tx.date,
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 10,
                        color: Color(0xFF7B8FA8))),
              ],
            ),
          ),
          Text(
            '${tx.type == 'credit' ? '+' : '-'}₹${tx.amount}',
            style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: tx.type == 'credit'
                    ? const Color(0xFF00C6AE)
                    : const Color(0xFFFF6B6B)),
          ),
        ]),
      );
}

// ─── Appointment Detail (Doctor view) ────────────────────────────────────────

class DoctorApptDetailScreen extends StatelessWidget {
  final String appointmentId;
  const DoctorApptDetailScreen({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: SafeArea(
          child: Column(children: [
            _DoctorHeader(
                title: 'Appointment Details',
                onBack: () => Navigator.pop(context)),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('📋', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    Text(
                      appointmentId,
                      style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6C63FF),
                          letterSpacing: 2),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Full detail view\n(connects to GET /api/appointments/{id})',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 13,
                          color: Color(0xFF7B8FA8)),
                    ),
                  ],
                ),
              ),
            ),
          ]),
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════════════════
// SHARED SUB-WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

class _DoctorHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final Widget? trailing;
  const _DoctorHeader(
      {required this.title, required this.onBack, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Row(children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: const Color(0xFF152238),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

class _DoctorLabel extends StatelessWidget {
  final String text;
  const _DoctorLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF7B8FA8)));
}

class _DateBox extends StatelessWidget {
  final String label, value;
  const _DateBox({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: const Color(0xFF152238),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.3))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 11,
                  color: Color(0xFF7B8FA8))),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ]),
      );
}

class _WithdrawField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;
  const _WithdrawField(
      {required this.ctrl,
      required this.hint,
      required this.icon,
      this.keyboardType,
      this.formatters});

  @override
  Widget build(BuildContext context) => Container(
        height: 48,
        decoration: BoxDecoration(
            color: const Color(0xFF1E3354),
            borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Icon(icon, color: const Color(0xFF4A6280), size: 18),
          ),
          Expanded(
            child: TextField(
              controller: ctrl,
              keyboardType: keyboardType,
              inputFormatters: formatters,
              style: const TextStyle(
                  fontFamily: 'Sora', fontSize: 13, color: Colors.white),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                    fontFamily: 'Sora',
                    color: Color(0xFF4A6280),
                    fontSize: 12),
                border: InputBorder.none,
              ),
            ),
          ),
        ]),
      );
}

class _MonthYearPicker extends StatelessWidget {
  final int month, year;
  final Function(int, int) onChanged;
  const _MonthYearPicker(
      {required this.month,
      required this.year,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return GestureDetector(
      onTap: () {
        // Cycle month backwards
        int newMonth = month == 1 ? 12 : month - 1;
        int newYear = month == 1 ? year - 1 : year;
        onChanged(newMonth, newYear);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
            color: const Color(0xFF152238),
            borderRadius: BorderRadius.circular(10)),
        child: Text('${months[month - 1]} $year',
            style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6C63FF))),
      ),
    );
  }
}

// ── Global helpers ────────────────────────────────────────────────────────────

void _showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message, style: const TextStyle(fontFamily: 'Sora')),
    backgroundColor:
        isError ? const Color(0xFFFF6B6B) : const Color(0xFF00C6AE),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.all(16),
  ));
}