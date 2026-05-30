import 'package:flutter/material.dart';
import '../bloc/dashboard_cubit.dart';
import '../../../core/router/route_names.dart';

class QuickActionCard extends StatelessWidget {
  final QuickActionItem action;

  const QuickActionCard({super.key, required this.action});

  Color get _color {
    // Parse hex color from API
    try {
      final hex = action.color.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF4F46E5);
    }
  }

  void _onTap(BuildContext context) {
    // Map API routes to named Flutter routes
    final routeMap = {
      '/appointment/search': RouteNames.doctorSearch,
      '/pharmacy/search': RouteNames.medicineSearch,
      '/lab-tests/search': RouteNames.testSearch,
      '/emergency': RouteNames.home, // Fallback until emergency flow is added.
    };

    final named = routeMap[action.route];
    if (named != null) {
      Navigator.pushNamed(context, named);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return GestureDetector(
      onTap: () => _onTap(context),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF152A45),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon container
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  action.icon,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              action.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
