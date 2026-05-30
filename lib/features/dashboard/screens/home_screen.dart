import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/dashboard_cubit.dart';
import '../widgets/critical_alert_banner.dart';
import '../widgets/health_stat_widget.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/upcoming_item_card.dart';
import '../../../core/router/route_names.dart';
import '../../../core/storage/secure_storage.dart';
import 'notifications_screen.dart'; // ✅ direct import, no go_router needed

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  static const _statColors = [
    Color(0xFF00C6AE),
    Color(0xFF6C63FF),
    Color(0xFFFF6B6B),
    Color(0xFFFFAA00),
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardCubit>().loadDashboard();
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await context.read<DashboardCubit>().refreshDashboard();
  }

  Future<void> _navigateToAppointments() async {
    final userId = await SecureStorage().getUserId();
    if (userId != null && mounted) {
      Navigator.pushNamed(
        context,
        RouteNames.myAppointments,
        arguments: {'userId': userId},
      );
    }
  }

  // ✅ KEY FIX: .then() reloads dashboard when we come back from notifications
  // This prevents the black screen caused by cubit being in NotificationsLoaded state
  void _navigateToNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    ).then((_) {
      if (mounted) {
        context.read<DashboardCubit>().loadDashboard();
      }
    });
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _firstName(String? fullName) {
    if (fullName == null || fullName.trim().isEmpty) return 'there';
    return fullName.trim().split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1F3A),
        body: BlocConsumer<DashboardCubit, DashboardState>(
          listener: (context, state) {
            if (state is DashboardLoaded) {
              _animCtrl.forward(from: 0);
            }
          },
          builder: (context, state) {
            if (state is DashboardLoading) {
              return const _DashboardSkeleton();
            }

            if (state is DashboardError) {
              return _ErrorView(
                message: state.message,
                onRetry: () => context.read<DashboardCubit>().loadDashboard(),
              );
            }

            if (state is DashboardLoaded) {
              return _DashboardBody(
                data: state.data,
                fadeAnim: _fadeAnim,
                greeting: _greeting(),
                firstName: _firstName(
                (state.data.user['name'] ?? state.data.user['full_name'])?.toString()
          ),
                statColors: _statColors,
                onRefresh: _onRefresh,
                onViewAppointments: _navigateToAppointments,
                onNotificationsTap: _navigateToNotifications, // ✅ passed down
              );
            }

            // ✅ Fallback: catches NotificationsLoaded / any other state
            // so HomeScreen never goes blank
            return const _DashboardSkeleton();
          },
        ),
      ),
    );
  }
}

// ── Main Dashboard Body ───────────────────────────────────────────────────────

class _DashboardBody extends StatelessWidget {
  final DashboardData data;
  final Animation<double> fadeAnim;
  final String greeting;
  final String firstName;
  final List<Color> statColors;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onViewAppointments;
  final VoidCallback onNotificationsTap; // ✅ new

  const _DashboardBody({
    required this.data,
    required this.fadeAnim,
    required this.greeting,
    required this.firstName,
    required this.statColors,
    required this.onRefresh,
    required this.onViewAppointments,
    required this.onNotificationsTap, // ✅ new
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fadeAnim,
      child: RefreshIndicator(
        onRefresh: onRefresh,
        color: const Color(0xFF00C6AE),
        backgroundColor: const Color(0xFF152A45),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _Header(
                greeting: greeting,
                firstName: firstName,
                notificationCount: data.notificationsCount,
                onNotificationsTap: onNotificationsTap, // ✅ passed down
              ),
            ),

            if (data.criticalAlerts.isNotEmpty)
              SliverToBoxAdapter(
                child: CriticalAlertBanner(alerts: data.criticalAlerts),
              ),

            const SliverToBoxAdapter(
              child: _SectionTitle(
                title: 'Quick Actions',
                padding: EdgeInsets.fromLTRB(20, 24, 20, 14),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: data.quickActions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => SizedBox(
                    width: 90,
                    child: QuickActionCard(action: data.quickActions[i]),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: _SectionTitle(
                title: 'Your Health Stats',
                padding: EdgeInsets.fromLTRB(20, 28, 20, 14),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: data.healthStats.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => SizedBox(
                    width: 130,
                    child: HealthStatWidget(
                      stat: data.healthStats[i],
                      accentColor: statColors[i % statColors.length],
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: _SectionTitle(
                title: 'Upcoming',
                trailing: data.upcoming.isNotEmpty ? 'View All' : null,
                onTrailingTap:
                    data.upcoming.isNotEmpty ? onViewAppointments : null,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
              ),
            ),

            if (data.upcoming.isEmpty)
              const SliverToBoxAdapter(child: _EmptyUpcoming())
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => UpcomingItemCard(item: data.upcoming[i]),
                    childCount: data.upcoming.length,
                  ),
                ),
              ),

            if (data.recentActivity.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: _SectionTitle(
                  title: 'Recent Activity',
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 14),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) =>
                        _ActivityTile(activity: data.recentActivity[i]),
                    childCount: data.recentActivity.length,
                  ),
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final String greeting;
  final String firstName;
  final int notificationCount;
  final VoidCallback onNotificationsTap; // ✅ new

  const _Header({
    required this.greeting,
    required this.firstName,
    required this.notificationCount,
    required this.onNotificationsTap, // ✅ new
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 20, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F2A45), Color(0xFF0B1F3A)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 14,
                    color: Color(0xFF8BA3C0),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      firstName,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text('👋', style: TextStyle(fontSize: 22)),
                  ],
                ),
              ],
            ),
          ),

          // ✅ FIXED: uses _navigateToNotifications via callback (no go_router)
          GestureDetector(
            onTap: onNotificationsTap,
            child: Stack(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3354),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.notifications_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                if (notificationCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF4757),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          notificationCount > 9 ? '9+' : '$notificationCount',
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          GestureDetector(
            onTap: () => Navigator.pushNamed(context, RouteNames.profile),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00C6AE), Color(0xFF0097A7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section Title ─────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;
  final EdgeInsets padding;

  const _SectionTitle({
    required this.title,
    this.trailing,
    this.onTrailingTap,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.2,
            ),
          ),
          if (trailing != null)
            GestureDetector(
              onTap: onTrailingTap,
              child: Text(
                trailing!,
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF00C6AE),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Activity Tile ─────────────────────────────────────────────────────────────

class _ActivityTile extends StatelessWidget {
  final RecentActivity activity;
  const _ActivityTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF152A45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(activity.icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              activity.action,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            activity.timestamp,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 11,
              color: Color(0xFF8BA3C0),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyUpcoming extends StatelessWidget {
  const _EmptyUpcoming();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF152A45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00C6AE).withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          const Text('📋', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          const Text(
            'No upcoming activities',
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Book an appointment or lab test\nto see it here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 12,
              color: Color(0xFF8BA3C0),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, RouteNames.doctorSearch),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF00C6AE).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF00C6AE).withValues(alpha: 0.3),
                ),
              ),
              child: const Text(
                'Book Now',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF00C6AE),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Skeleton Loading ──────────────────────────────────────────────────────────

class _DashboardSkeleton extends StatefulWidget {
  const _DashboardSkeleton();

  @override
  State<_DashboardSkeleton> createState() => _DashboardSkeletonState();
}

class _DashboardSkeletonState extends State<_DashboardSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final shimmerColor = Color.lerp(
          const Color(0xFF152A45),
          const Color(0xFF1E3A5F),
          _anim.value,
        )!;

        return SingleChildScrollView(
          padding:
              EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Shimmer(w: 100, h: 14, color: shimmerColor),
                          const SizedBox(height: 8),
                          _Shimmer(w: 160, h: 26, color: shimmerColor),
                        ],
                      ),
                    ),
                    _Shimmer(w: 48, h: 48, r: 14, color: shimmerColor),
                    const SizedBox(width: 10),
                    _Shimmer(w: 48, h: 48, r: 14, color: shimmerColor),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    4,
                    (_) => _Shimmer(w: 75, h: 100, r: 18, color: shimmerColor),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: 4,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, __) =>
                      _Shimmer(w: 130, h: 140, r: 18, color: shimmerColor),
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: List.generate(
                    3,
                    (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _Shimmer(
                          w: double.infinity,
                          h: 72,
                          r: 18,
                          color: shimmerColor),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Shimmer extends StatelessWidget {
  final double w, h;
  final double r;
  final Color color;
  const _Shimmer(
      {required this.w, required this.h, this.r = 8, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: w == double.infinity ? null : w,
        height: h,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(r),
        ),
      );
}

// ── Error View ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😕', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 20),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                color: Color(0xFF8BA3C0),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C6AE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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