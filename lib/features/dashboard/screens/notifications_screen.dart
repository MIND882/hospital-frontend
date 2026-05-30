import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/dashboard_cubit.dart';
// ✅ go_router import REMOVED — plain Navigator used

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    context.read<DashboardCubit>().loadNotifications();
  }

  void _toggleFilter() {
    setState(() => _unreadOnly = !_unreadOnly);
    context.read<DashboardCubit>().loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1F3A),
        body: SafeArea(
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    // ✅ FIXED: plain Navigator.pop — no go_router needed
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3354),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Notifications',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    // Filter toggle
                    GestureDetector(
                      onTap: _toggleFilter,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: _unreadOnly
                              ? const Color(0xFF00C6AE).withValues(alpha: 0.15)
                              : const Color(0xFF1E3354),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _unreadOnly
                                ? const Color(0xFF00C6AE)
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Unread',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _unreadOnly
                                ? const Color(0xFF00C6AE)
                                : const Color(0xFF8BA3C0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── List ────────────────────────────────────────────────────
              Expanded(
                child: BlocBuilder<DashboardCubit, DashboardState>(
                  builder: (context, state) {
                    if (state is NotificationsLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF00C6AE),
                        ),
                      );
                    }

                    if (state is NotificationsLoaded) {
                      if (state.notifications.isEmpty) {
                        return const _EmptyNotifications();
                      }
                      return RefreshIndicator(
                        onRefresh: () =>
                            context.read<DashboardCubit>().loadNotifications(),
                        color: const Color(0xFF00C6AE),
                        backgroundColor: const Color(0xFF152A45),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: state.notifications.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) => _NotificationTile(
                            item: state.notifications[i],
                            onTap: () {
                              if (!state.notifications[i].isRead) {
                                context
                                    .read<DashboardCubit>()
                                    .markNotificationRead(
                                        state.notifications[i].id);
                              }
                            },
                          ),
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
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback onTap;
  const _NotificationTile({required this.item, required this.onTap});

  Color get _typeColor {
    switch (item.type) {
      case 'appointment':
        return const Color(0xFF00C6AE);
      case 'lab':
        return const Color(0xFF6C63FF);
      case 'pharmacy':
        return const Color(0xFFFF6B6B);
      case 'payment':
        return const Color(0xFFFFAA00);
      default:
        return const Color(0xFF8BA3C0);
    }
  }

  String get _typeIcon {
    switch (item.type) {
      case 'appointment':
        return '🩺';
      case 'lab':
        return '🔬';
      case 'pharmacy':
        return '💊';
      case 'payment':
        return '💳';
      default:
        return '🔔';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: item.isRead
              ? const Color(0xFF152A45)
              : _typeColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isRead
                ? Colors.transparent
                : _typeColor.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _typeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(_typeIcon, style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13,
                            fontWeight: item.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _typeColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.message,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      color: Color(0xFF8BA3C0),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.createdAt,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 11,
                      color: Color(0xFF4A6580),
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

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🔕', style: TextStyle(fontSize: 56)),
          SizedBox(height: 20),
          Text(
            'No notifications yet',
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'We\'ll notify you about appointments,\nlab results & orders.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 13,
              color: Color(0xFF8BA3C0),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}