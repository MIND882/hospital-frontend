import 'package:flutter/material.dart';
import '../bloc/dashboard_cubit.dart';

class HealthStatWidget extends StatelessWidget {
  final HealthStat stat;
  final Color accentColor;

  const HealthStatWidget({
    super.key,
    required this.stat,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF152A45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(stat.icon, style: const TextStyle(fontSize: 16)),
      ),
    ),

    const SizedBox(height: 6),

    Text(
      stat.value,
      style: TextStyle(
        fontFamily: 'Sora',
        fontSize: 24, // ✅ reduced
        fontWeight: FontWeight.w800,
        color: accentColor,
        height: 1,
      ),
    ),

    const SizedBox(height: 2),

    Flexible(
      child: Text(
        stat.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 11,
          color: Color(0xFF8BA3C0),
        ),
      ),
    ),
  ],
),
    );
  }
}