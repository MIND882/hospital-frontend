import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/appointment_cubit.dart';
import '../bloc/appointment_state.dart';
import '../widgets/slot_chip.dart';

class RescheduleScreen extends StatefulWidget {
  final String appointmentId;
  final int doctorId;

  const RescheduleScreen({
    super.key,
    required this.appointmentId,
    required this.doctorId,
  });

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  SlotModel? _selectedSlot;
  List<SlotModel> _slots = [];
  bool _loadingSlots = false;

  @override
  void initState() {
    super.initState();
    _fetchSlots();
  }

  Future<void> _fetchSlots() async {
    setState(() {
      _loadingSlots = true;
      _selectedSlot = null;
    });
    context.read<AppointmentCubit>().getDoctorSlots(
          doctorId: widget.doctorId,
          date: _selectedDate,
        );
  }

  void _confirm() {
    if (_selectedSlot == null) return;
    context.read<AppointmentCubit>().rescheduleAppointment(
          appointmentId: widget.appointmentId,
          newSlotId: _selectedSlot!.id,
          newDate: _selectedDate,
        );
  }

  String _formatDate(DateTime d) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppointmentCubit, AppointmentState>(
      listener: (context, state) {
        if (state is SlotsLoaded) {
          setState(() {
            _slots = state.slots;
            _loadingSlots = false;
          });
        }
        if (state is AppointmentRescheduled) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Rescheduled to ${state.newDate} at ${state.newTime}',
                style: const TextStyle(fontFamily: 'Sora'),
              ),
              backgroundColor: const Color(0xFF00C6AE),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
          Navigator.pop(context);
          Navigator.pop(context);
        }
        if (state is AppointmentError) {
          setState(() => _loadingSlots = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message,
                  style: const TextStyle(fontFamily: 'Sora')),
              backgroundColor: const Color(0xFFFF6B6B),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AppointmentLoading;
        return Scaffold(
          backgroundColor: const Color(0xFF0B1F3A),
          body: SafeArea(
            child: Column(
              children: [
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
                        'Reschedule',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 20,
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
                        const Text(
                          'Select New Date',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Date strip
                        SizedBox(
                          height: 72,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 14,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (ctx, i) {
                              final day = DateTime.now()
                                  .add(Duration(days: i + 1));
                              final isSelected =
                                  _selectedDate.day == day.day &&
                                      _selectedDate.month == day.month;
                              const weekDays = ['Mon', 'Tue', 'Wed', 'Thu',
                                  'Fri', 'Sat', 'Sun'];
                              return GestureDetector(
                                onTap: () {
                                  setState(() => _selectedDate = day);
                                  _fetchSlots();
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 56,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFF00C6AE)
                                        : const Color(0xFF152A45),
                                    borderRadius: BorderRadius.circular(14),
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
                                          fontSize: 20,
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

                        const SizedBox(height: 24),

                        const Text(
                          'Available Slots',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (_loadingSlots)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(
                                  color: Color(0xFF00C6AE)),
                            ),
                          )
                        else if (_slots.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: const Color(0xFF152A45),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Text(
                                'No slots available for this date.\nTry another date.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 13,
                                  color: Color(0xFF8BA3C0),
                                  height: 1.5,
                                ),
                              ),
                            ),
                          )
                        else
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: _slots
                                .map((s) => SlotChip(
                                      slot: s,
                                      isSelected: _selectedSlot?.id == s.id,
                                      onTap: () =>
                                          setState(() => _selectedSlot = s),
                                    ))
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),

                // Confirm button
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _selectedSlot != null ? 1.0 : 0.5,
                    child: SizedBox(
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
                            onTap: isLoading || _selectedSlot == null
                                ? null
                                : _confirm,
                            child: Center(
                              child: isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Text(
                                      _selectedSlot != null
                                          ? 'Confirm Reschedule · ${_formatDate(_selectedDate)}'
                                          : 'Select a Slot',
                                      style: const TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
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
        );
      },
    );
  }
}