import 'package:flutter/material.dart';
import '../bloc/dashboard_cubit.dart';

class UpcomingItemCard extends StatelessWidget {
  final UpcomingItem item;
  const UpcomingItemCard({super.key, required this.item});

  Color get _typeColor {
    switch (item.type) {
      case 'appointment':
        return const Color(0xFF00C6AE);
      case 'lab_test':
        return const Color(0xFF6C63FF);
      case 'order':
        return const Color(0xFFFF6B6B);
      default:
        return const Color(0xFF8BA3C0);
    }
  }

  Color get _statusColor {
    switch (item.status.toLowerCase()) {
      case 'confirmed':
      case 'scheduled':
        return const Color(0xFF00C6AE);
      case 'processing':
      case 'collected':
        return const Color(0xFFFFAA00);
      case 'cancelled':
        return const Color(0xFFFF6B6B);
      default:
        return const Color(0xFF8BA3C0);
    }
  }

  String get _formattedDate {
    try {
      final parts = item.date.split('-');
      if (parts.length == 3) {
        final months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        final m = int.tryParse(parts[1]) ?? 0;
        return '${parts[2]} ${months[m]}';
      }
    } catch (_) {}
    return item.date;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF152A45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _typeColor.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _typeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(item.icon, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 12,
                    color: Color(0xFF8BA3C0),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Date + Status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formattedDate,
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    item.time,
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 11,
                      color: _statusColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}