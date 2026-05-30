import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/doctor_cubit.dart';
import '../../../core/router/route_names.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});
  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    // ── CHANGE 1: BlocConsumer wrap for logout navigation ──────────────────
    return BlocListener<DoctorCubit, DoctorState>(
      listener: (context, state) {
        if (state is DoctorLoggedOut) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            RouteNames.doctorLogin,
            (_) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: BlocBuilder<DoctorCubit, DoctorState>(
          builder: (context, state) {
            if (state is DoctorLoading) return const _LoadingBody();
            if (state is DoctorError) {
              return _ErrorBody(
                  message: state.message,
                  onRetry: () => context.read<DoctorCubit>().loadDashboard());
            }
            if (state is DoctorDashboardLoaded) {
              return _DashBody(state: state);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _DashBody extends StatelessWidget {
  final DoctorDashboardLoaded state;
  const _DashBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DoctorCubit>();
    final profile = cubit.currentProfile;
    final a = state.analytics;
    final w = state.wallet;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async => cubit.loadDashboard(),
        color: const Color(0xFF6C63FF),
        backgroundColor: const Color(0xFF152238),
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good ${_greeting()},',
                            style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 14,
                                color: Color(0xFF7B8FA8)),
                          ),
                          Text(
                            'Dr. ${profile?.name.split(' ').first ?? 'Doctor'} 👨‍⚕️',
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (profile != null && !profile.isVerified)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFAA00).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFFFFAA00).withValues(alpha: 0.3)),
                        ),
                        child: const Text('Pending Verification',
                            style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFFFAA00))),
                      ),
                    const SizedBox(width: 10),

                    // ── CHANGE 2: Logout button ────────────────────────────
                    GestureDetector(
                      onTap: () => _confirmLogout(context),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B6B).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFFF6B6B).withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFFF6B6B),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Wallet balance hero
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: GestureDetector(
                  onTap: () =>
                      Navigator.pushNamed(context, RouteNames.doctorWallet),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF4A42CC)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Wallet Balance',
                                  style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 13,
                                      color: Colors.white70)),
                              const SizedBox(height: 6),
                              Text(
                                '₹${w.currentBalance}',
                                style: const TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.5),
                              ),
                              const SizedBox(height: 6),
                              Text('₹${w.totalEarned} earned total',
                                  style: const TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 12,
                                      color: Colors.white60)),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('Withdraw',
                                  style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Stats grid
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('This Month',
                        style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    const SizedBox(height: 14),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.5,
                      children: [
                        _StatCard(
                            label: 'Appointments',
                            value: '${a.totalAppointments}',
                            icon: '📅',
                            color: const Color(0xFF6C63FF)),
                        _StatCard(
                            label: 'Completed',
                            value: '${a.completed}',
                            icon: '✅',
                            color: const Color(0xFF00C6AE)),
                        _StatCard(
                            label: 'Earnings',
                            value: '₹${a.earningsThisMonth}',
                            icon: '💰',
                            color: const Color(0xFFFFAA00)),
                        _StatCard(
                            label: 'Rating',
                            value: a.averageRating.toStringAsFixed(1),
                            icon: '⭐',
                            color: const Color(0xFFFF6B6B)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Quick actions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Quick Access',
                        style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _QuickBtn(
                            icon: '🗓',
                            label: 'Today',
                            onTap: () => Navigator.pushNamed(
                                context, RouteNames.doctorToday)),
                        _QuickBtn(
                            icon: '📋',
                            label: 'Schedule',
                            onTap: () => Navigator.pushNamed(
                                context, RouteNames.doctorSchedule)),
                        _QuickBtn(
                            icon: '📊',
                            label: 'Analytics',
                            onTap: () => Navigator.pushNamed(
                                context, RouteNames.doctorAnalytics)),
                        _QuickBtn(
                            icon: '🏖',
                            label: 'Leave',
                            onTap: () => Navigator.pushNamed(
                                context, RouteNames.doctorLeave)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Today's appointments
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Today's Queue",
                        style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, RouteNames.doctorToday),
                      child: const Text('View All',
                          style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 13,
                              color: Color(0xFF6C63FF),
                              fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
              ),
            ),

            if (state.todayAppointments.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF152238),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Center(
                      child: Column(children: [
                        Text('🎉', style: TextStyle(fontSize: 36)),
                        SizedBox(height: 10),
                        Text('No appointments today',
                            style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                        SizedBox(height: 4),
                        Text('Enjoy your free day!',
                            style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 12,
                                color: Color(0xFF7B8FA8))),
                      ]),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _TodayAptTile(
                        appointment: state.todayAppointments[i]),
                    childCount: state.todayAppointments.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}

// ── Logout Confirmation Dialog ────────────────────────────────────────────────

void _confirmLogout(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF152238),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Logout?',
        style: TextStyle(
            fontFamily: 'Sora',
            fontWeight: FontWeight.w700,
            color: Colors.white),
      ),
      content: const Text(
        'Are you sure you want to log out of the doctor portal?',
        style: TextStyle(
            fontFamily: 'Sora', fontSize: 13, color: Color(0xFF7B8FA8)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel',
              style: TextStyle(
                  fontFamily: 'Sora', color: Color(0xFF7B8FA8))),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            context.read<DoctorCubit>().logout();
          },
          child: const Text('Logout',
              style: TextStyle(
                  fontFamily: 'Sora',
                  color: Color(0xFFFF6B6B),
                  fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
}

// ── Sub-widgets (unchanged) ───────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label, value, icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF152238),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: color)),
                Text(label,
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11,
                        color: Color(0xFF7B8FA8))),
              ],
            ),
          ],
        ),
      );
}

class _QuickBtn extends StatelessWidget {
  final String icon, label;
  final VoidCallback onTap;
  const _QuickBtn(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF152238),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(icon, style: const TextStyle(fontSize: 22)),
                const SizedBox(height: 4),
                Text(label,
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF7B8FA8))),
              ],
            ),
          ),
        ),
      );
}

class _TodayAptTile extends StatelessWidget {
  final TodayAppointment appointment;
  const _TodayAptTile({required this.appointment});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF152238),
          borderRadius: BorderRadius.circular(16),
          border: appointment.isEmergency
              ? Border.all(color: const Color(0xFFFF6B6B).withValues(alpha: 0.4))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  appointment.patientName.isNotEmpty
                      ? appointment.patientName[0].toUpperCase()
                      : 'P',
                  style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6C63FF)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(appointment.patientName,
                          style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      if (appointment.isEmergency) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                              color: const Color(0xFFFF6B6B).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6)),
                          child: const Text('Emergency',
                              style: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFFF6B6B))),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    appointment.reason ?? appointment.consultationType,
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12,
                        color: Color(0xFF7B8FA8)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(appointment.time,
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6C63FF))),
                if (appointment.patientAge != null)
                  Text('${appointment.patientAge} yrs',
                      style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 11,
                          color: Color(0xFF7B8FA8))),
              ],
            ),
          ],
        ),
      );
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();
  @override
  Widget build(BuildContext context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
      );
}

class _ErrorBody extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorBody({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😕', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 14),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontFamily: 'Sora',
                    color: Color(0xFF7B8FA8),
                    fontSize: 13)),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF),
                    borderRadius: BorderRadius.circular(12)),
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