part of 'dashboard_cubit.dart';

abstract class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardData data;
  DashboardLoaded(this.data);
}

class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
}

class NotificationsLoaded extends DashboardState {
  final List<NotificationItem> notifications;
  final int unreadCount;
  NotificationsLoaded({required this.notifications, required this.unreadCount});
}

class NotificationsLoading extends DashboardState {}

// ── Data Models ───────────────────────────────────────────────────────────────

class DashboardData {
  final Map<String, dynamic> user;
  final List<QuickActionItem> quickActions;
  final List<UpcomingItem> upcoming;
  final List<HealthStat> healthStats;
  final List<RecentActivity> recentActivity;
  final int notificationsCount;
  final List<CriticalAlert> criticalAlerts;

  const DashboardData({
    required this.user,
    required this.quickActions,
    required this.upcoming,
    required this.healthStats,
    required this.recentActivity,
    required this.notificationsCount,
    required this.criticalAlerts,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      user: Map<String, dynamic>.from(json['user'] ?? {}),
      quickActions: (json['quick_actions'] as List? ?? [])
          .map((e) => QuickActionItem.fromJson(e))
          .toList(),
      upcoming: (json['upcoming'] as List? ?? [])
          .map((e) => UpcomingItem.fromJson(e))
          .toList(),
      healthStats: (json['health_stats'] as List? ?? [])
          .map((e) => HealthStat.fromJson(e))
          .toList(),
      recentActivity: (json['recent_activity'] as List? ?? [])
          .map((e) => RecentActivity.fromJson(e))
          .toList(),
      notificationsCount: json['notifications_count'] ?? 0,
      criticalAlerts: (json['critical_alerts'] as List? ?? [])
          .map((e) => CriticalAlert.fromJson(e))
          .toList(),
    );
  }
}

class QuickActionItem {
  final String id;
  final String title;
  final String icon;
  final String route;
  final String color;

  const QuickActionItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.route,
    required this.color,
  });

  factory QuickActionItem.fromJson(Map<String, dynamic> json) => QuickActionItem(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        icon: json['icon'] ?? '',
        route: json['route'] ?? '',
        color: json['color'] ?? '#4F46E5',
      );
}

class UpcomingItem {
  final String id;
  final String type; // appointment / lab_test / order
  final String title;
  final String subtitle;
  final String date;
  final String time;
  final String status;
  final String icon;

  const UpcomingItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.time,
    required this.status,
    required this.icon,
  });

  factory UpcomingItem.fromJson(Map<String, dynamic> json) => UpcomingItem(
        id: json['id']?.toString() ?? '',
        type: json['type'] ?? '',
        title: json['title'] ?? '',
        subtitle: json['subtitle'] ?? '',
        date: json['date'] ?? '',
        time: json['time'] ?? '',
        status: json['status'] ?? '',
        icon: json['icon'] ?? '📅',
      );
}

class HealthStat {
  final String label;
  final String value;
  final String icon;
  final String? trend;

  const HealthStat({
    required this.label,
    required this.value,
    required this.icon,
    this.trend,
  });

  factory HealthStat.fromJson(Map<String, dynamic> json) => HealthStat(
        label: json['label'] ?? '',
        value: json['value'] ?? '0',
        icon: json['icon'] ?? '',
        trend: json['trend'],
      );
}

class RecentActivity {
  final String action;
  final String timestamp;
  final String icon;

  const RecentActivity({
    required this.action,
    required this.timestamp,
    required this.icon,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) => RecentActivity(
        action: json['action'] ?? '',
        timestamp: json['timestamp'] ?? '',
        icon: json['icon'] ?? '📝',
      );
}

class CriticalAlert {
  final String type;
  final String title;
  final String message;
  final String priority;
  final String icon;

  const CriticalAlert({
    required this.type,
    required this.title,
    required this.message,
    required this.priority,
    required this.icon,
  });

  factory CriticalAlert.fromJson(Map<String, dynamic> json) => CriticalAlert(
        type: json['type'] ?? '',
        title: json['title'] ?? '',
        message: json['message'] ?? '',
        priority: json['priority'] ?? 'low',
        icon: json['icon'] ?? '⚠️',
      );
}

class NotificationItem {
  final int id;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final String createdAt;

  const NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: json['id'] ?? 0,
        type: json['type'] ?? '',
        title: json['title'] ?? '',
        message: json['message'] ?? '',
        isRead: json['is_read'] ?? false,
        createdAt: json['created_at'] ?? '',
      );
}