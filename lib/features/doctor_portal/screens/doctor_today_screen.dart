import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/doctor_cubit.dart';
import '../../../core/router/route_names.dart';

class DoctorTodayScreen extends StatefulWidget {
  const DoctorTodayScreen({super.key});
  @override
  State<DoctorTodayScreen> createState() => _DoctorTodayScreenState();
}

class _DoctorTodayScreenState extends State<DoctorTodayScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().loadTodayAppointments();
  }

  void _showCompleteDialog(TodayAppointment apt) {
    final diagCtrl = TextEditingController();
    bool followUp = false;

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
                        borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 20),
              const Text('Complete Consultation',
                  style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
              const SizedBox(height: 6),
              Text('Patient: ${apt.patientName}',
                  style: const TextStyle(
                      fontFamily: 'Sora',
                      color: Color(0xFF7B8FA8),
                      fontSize: 13)),
              const SizedBox(height: 20),
              const Text('Diagnosis (optional)',
                  style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 13,
                      color: Color(0xFF7B8FA8))),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: const Color(0xFF1E3354),
                    borderRadius: BorderRadius.circular(12)),
                child: TextField(
                  controller: diagCtrl,
                  maxLines: 3,
                  style: const TextStyle(
                      fontFamily: 'Sora', fontSize: 13, color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Enter diagnosis...',
                    hintStyle: TextStyle(
                        fontFamily: 'Sora', color: Color(0xFF4A6280)),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Switch(
                    value: followUp,
                    activeThumbColor: const Color(0xFF6C63FF),
                    onChanged: (v) => setModal(() => followUp = v),
                  ),
                  const SizedBox(width: 10),
                  const Text('Follow-up required',
                      style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 13,
                          color: Colors.white)),
                ],
              ),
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
                        Navigator.pop(ctx);
                        context.read<DoctorCubit>().completeAppointment(
                              appointmentId: apt.id,
                              diagnosis: diagCtrl.text.trim().isEmpty
                                  ? null
                                  : diagCtrl.text.trim(),
                              followUpRequired: followUp,
                            );
                      },
                      child: const Center(
                          child: Text('Mark as Completed',
                              style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white))),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: SafeArea(
        child: BlocConsumer<DoctorCubit, DoctorState>(
          listener: (context, state) {
            if (state is AppointmentCompleted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                    '✅ Appointment completed. ₹${state.feeCredited} credited.',
                    style: const TextStyle(fontFamily: 'Sora')),
                backgroundColor: const Color(0xFF00C6AE),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              ));
              context.read<DoctorCubit>().loadTodayAppointments();
            }
          },
          builder: (context, state) {
            return Column(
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
                              color: const Color(0xFF152238),
                              borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Today's Queue",
                                style: TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                            Text(
                              _todayStr(),
                              style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 12,
                                  color: Color(0xFF7B8FA8)),
                            ),
                          ],
                        ),
                      ),
                      if (state is TodayAppointmentsLoaded)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color:
                                  const Color(0xFF6C63FF).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(
                              '${state.appointments.length} patients',
                              style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF6C63FF))),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Builder(builder: (context) {
                    if (state is DoctorLoading) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF6C63FF)));
                    }
                    if (state is DoctorError) {
                      return Center(
                          child: Text(state.message,
                              style: const TextStyle(
                                  fontFamily: 'Sora',
                                  color: Color(0xFF7B8FA8))));
                    }
                    if (state is TodayAppointmentsLoaded) {
                      if (state.appointments.isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('🎉', style: TextStyle(fontSize: 56)),
                              SizedBox(height: 16),
                              Text('No appointments today',
                                  style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white)),
                              SizedBox(height: 8),
                              Text('Your schedule is clear!',
                                  style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 13,
                                      color: Color(0xFF7B8FA8))),
                            ],
                          ),
                        );
                      }
                      return RefreshIndicator(
                        onRefresh: () async => context
                            .read<DoctorCubit>()
                            .loadTodayAppointments(),
                        color: const Color(0xFF6C63FF),
                        backgroundColor: const Color(0xFF152238),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: state.appointments.length,
                          itemBuilder: (ctx, i) {
                            final apt = state.appointments[i];
                            return _AptCard(
                              apt: apt,
                              index: i + 1,
                              onComplete: () => _showCompleteDialog(apt),
                              onView: () => Navigator.pushNamed(context,
                                  RouteNames.doctorApptDetail,
                                  arguments: {'appointmentId': apt.id}),
                            );
                          },
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _todayStr() {
    final d = DateTime.now();
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const days = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday]}, ${d.day} ${months[d.month]} ${d.year}';
  }
}

class _AptCard extends StatelessWidget {
  final TodayAppointment apt;
  final int index;
  final VoidCallback onComplete, onView;
  const _AptCard(
      {required this.apt,
      required this.index,
      required this.onComplete,
      required this.onView});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onView,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF152238),
            borderRadius: BorderRadius.circular(18),
            border: apt.isEmergency
                ? Border.all(
                    color: const Color(0xFFFF6B6B).withValues(alpha: 0.4))
                : null,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // Queue number
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text('$index',
                          style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF6C63FF))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(apt.patientName,
                            style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        Text(
                          '${apt.patientAge != null ? "${apt.patientAge} yrs • " : ""}${apt.consultationType}',
                          style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 12,
                              color: Color(0xFF7B8FA8)),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(apt.time,
                          style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6C63FF))),
                      if (apt.isEmergency)
                        const Text('🚨 Emergency',
                            style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 10,
                                color: Color(0xFFFF6B6B))),
                    ],
                  ),
                ],
              ),
              if (apt.reason != null || apt.symptoms.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: const Color(0xFF1E3354),
                      borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    apt.reason ??
                        apt.symptoms.take(3).join(', '),
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12,
                        color: Color(0xFF7B8FA8)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              GestureDetector(
                onTap: onComplete,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C6AE).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFF00C6AE).withValues(alpha: 0.25)),
                  ),
                  child: const Center(
                    child: Text('Mark as Completed',
                        style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF00C6AE))),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}