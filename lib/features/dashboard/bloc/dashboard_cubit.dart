import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/dashboard_repository.dart';

part 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository _repo;

  DashboardCubit({required DashboardRepository repo})
      : _repo = repo,
        super(DashboardInitial());

  // ─── Load Dashboard ───────────────────────────────────────────────────────

  Future<void> loadDashboard() async {
    emit(DashboardLoading());
    try {
      final result = await _repo.getDashboard();
      result.fold(
        (error) => emit(DashboardError(error)),
        (data) => emit(DashboardLoaded(DashboardData.fromJson(data))),
      );
    } catch (e) {
      emit(DashboardError('Failed to load dashboard.'));
    }
  }

  // ─── Refresh ──────────────────────────────────────────────────────────────

  Future<void> refreshDashboard() async {
    try {
      final result = await _repo.getDashboard();
      result.fold(
        (error) {
          if (state is! DashboardLoaded) emit(DashboardError(error));
        },
        (data) => emit(DashboardLoaded(DashboardData.fromJson(data))),
      );
    } catch (_) {}
  }

  // ─── Load Notifications ───────────────────────────────────────────────────

  Future<void> loadNotifications({bool unreadOnly = false}) async {
    emit(NotificationsLoading());
    try {
      final result = await _repo.getNotifications(unreadOnly: unreadOnly);
      result.fold(
        (error) => emit(DashboardError(error)),
        (data) => emit(NotificationsLoaded(
          notifications: (data['notifications'] as List? ?? [])
              .map((e) => NotificationItem.fromJson(e))
              .toList(),
          unreadCount: data['unread_count'] ?? 0,
        )),
      );
    } catch (e) {
      emit(DashboardError('Failed to load notifications.'));
    }
  }

  // ─── Mark Notification Read ───────────────────────────────────────────────

  Future<void> markNotificationRead(int notificationId) async {
    try {
      await _repo.markNotificationRead(notificationId);
      if (state is NotificationsLoaded) {
        final current = state as NotificationsLoaded;
        final updated = current.notifications.map((n) {
          if (n.id == notificationId) {
            return NotificationItem(
              id: n.id,
              type: n.type,
              title: n.title,
              message: n.message,
              isRead: true,
              createdAt: n.createdAt,
            );
          }
          return n;
        }).toList();
        emit(NotificationsLoaded(
          notifications: updated,
          unreadCount: updated.where((n) => !n.isRead).length,
        ));
      }
    } catch (_) {}
  }
}