import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/appointment_cubit.dart';
import '../bloc/appointment_state.dart';
import '../widgets/appointment_tile.dart';
import '../../../core/router/route_names.dart';
import '../../../core/storage/secure_storage.dart';

class MyAppointmentsScreen extends StatefulWidget {
  final int userId;
  const MyAppointmentsScreen({super.key, required this.userId});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String? cancellingId;
  late int _userId;

  static const _tabs = ['Upcoming', 'All', 'Completed', 'Cancelled'];
  static const _tabStatus = [null, null, 'completed', 'cancelled'];
  static const _tabUpcoming = [true, false, false, false];

  @override
  void initState() {
    super.initState();
    _userId = widget.userId;
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) _load(_tabCtrl.index);
    });
    
    // If userId is 0, fetch from storage
    if (_userId == 0) {
      _fetchUserIdAndLoad();
    } else {
      _load(0);
    }
  }

  Future<void> _fetchUserIdAndLoad() async {
    final userId = await SecureStorage().getUserId();
    if (mounted && userId != null) {
      setState(() => _userId = userId);
      _load(0);
    }
  }

  void _load(int tabIndex) {
    context.read<AppointmentCubit>().loadMyAppointments(
          userId: _userId,
          status: _tabStatus[tabIndex],
          upcomingOnly: _tabUpcoming[tabIndex],
        );
  }

  Future<void> _cancelAppointment(String appointmentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF152A45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Cancel Appointment?',
          style: TextStyle(
              fontFamily: 'Sora',
              fontWeight: FontWeight.w700,
              color: Colors.white),
        ),
        content: const Text(
          'This action cannot be undone. The time slot will be freed for other patients.',
          style: TextStyle(
              fontFamily: 'Sora', fontSize: 13, color: Color(0xFF8BA3C0)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep',
                style: TextStyle(fontFamily: 'Sora', color: Color(0xFF8BA3C0))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel Appointment',
                style: TextStyle(
                    fontFamily: 'Sora',
                    color: Color(0xFFFF6B6B),
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => cancellingId = appointmentId);
      if (mounted) {
        context.read<AppointmentCubit>().cancelAppointment(appointmentId);
      }
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1F3A),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────────────────────────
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
                  const Expanded(
                    child: Text(
                      'My Appointments',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  // Book new appointment
                  GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, RouteNames.doctorSearch),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C6AE).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF00C6AE).withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Icon(Icons.add_rounded,
                          color: Color(0xFF00C6AE), size: 22),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Tabs ───────────────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF152A45),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabCtrl,
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF8BA3C0),
                labelStyle: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                indicator: BoxDecoration(
                  color: const Color(0xFF00C6AE),
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                tabs: _tabs
                    .map((t) => Tab(
                          height: 40,
                          child: Text(t),
                        ))
                    .toList(),
              ),
            ),

            const SizedBox(height: 16),

            // ── Content ────────────────────────────────────────────────────
            Expanded(
              child: BlocConsumer<AppointmentCubit, AppointmentState>(
                listener: (context, state) {
                  if (state is AppointmentCancelled) {
                    setState(() => cancellingId = null);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Appointment cancelled',
                            style: TextStyle(fontFamily: 'Sora')),
                        backgroundColor: const Color(0xFF00C6AE),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.all(16),
                      ),
                    );
                    _load(_tabCtrl.index);
                  }
                },
                builder: (context, state) {
                  if (state is AppointmentLoading) {
                    return const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF00C6AE)),
                    );
                  }

                  if (state is AppointmentError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('😕', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          Text(
                            state.message,
                            style: const TextStyle(
                                fontFamily: 'Sora',
                                color: Color(0xFF8BA3C0),
                                fontSize: 13),
                          ),
                          const SizedBox(height: 20),
                          GestureDetector(
                            onTap: () => _load(_tabCtrl.index),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00C6AE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('Retry',
                                  style: TextStyle(
                                      fontFamily: 'Sora',
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is MyAppointmentsLoaded) {
                    if (state.appointments.isEmpty) {
                      return _EmptyAppointments(
                        onBook: () => Navigator.pushNamed(
                            context, RouteNames.doctorSearch),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async => _load(_tabCtrl.index),
                      color: const Color(0xFF00C6AE),
                      backgroundColor: const Color(0xFF152A45),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: state.appointments.length,
                        itemBuilder: (context, i) {
                          final apt = state.appointments[i];
                          return AppointmentTile(
                            appointment: apt,
                            onTap: () => Navigator.pushNamed(
                              context,
                              RouteNames.appointmentDetail,
                              arguments: {'appointmentId': apt.id},
                            ),
                            onCancel: apt.canCancel
                                ? () => _cancelAppointment(apt.id)
                                : null,
                          );
                        },
                      ),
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
}

class _EmptyAppointments extends StatelessWidget {
  final VoidCallback onBook;
  const _EmptyAppointments({required this.onBook});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📋', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            const Text(
              'No appointments found',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Book your first appointment\nwith a top doctor near you.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                color: Color(0xFF8BA3C0),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onBook,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C6AE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Book Now',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
