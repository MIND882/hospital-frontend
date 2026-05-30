import 'package:flutter/material.dart';
import '../bloc/appointment_state.dart';

class SlotChip extends StatelessWidget {
  final SlotModel slot;
  final bool isSelected;
  final VoidCallback onTap;

  const SlotChip({
    super.key,
    required this.slot,
    required this.isSelected,
    required this.onTap,
  });

  Color get _periodColor {
    switch (slot.period) {
      case 'morning':
        return const Color(0xFFFFAA00);
      case 'afternoon':
        return const Color(0xFF6C63FF);
      default:
        return const Color(0xFF00C6AE);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _periodColor;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : const Color(0xFF152A45),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : const Color(0xFF2D4D6E),
            width: 1.5,
          ),
        ),
        child: Text(
          slot.display,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 13,
            fontWeight:
                isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? color : const Color(0xFF8BA3C0),
          ),
        ),
      ),
    );
  }
}