import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../models/focus_block.dart';

/// Horizontal day-of-week selector strip
class DayTimeline extends StatelessWidget {
  final int selectedDay; // 1=Mon, 7=Sun
  final ValueChanged<int> onDaySelected;

  const DayTimeline({
    super.key,
    required this.selectedDay,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday;
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 7,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = index + 1;
          final isSelected = day == selectedDay;
          final isToday = day == today;

          return GestureDetector(
            onTap: () => onDaySelected(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.indigoPrimary
                    : AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.mint
                      : isToday
                          ? AppColors.indigoLight.withValues(alpha: 0.6)
                          : const Color(0xFF263352),
                  width: isSelected ? 1.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.mint.withValues(alpha: 0.2),
                          blurRadius: 12,
                        ),
                      ]
                    : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    WeekDay.shortName(day),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.slate,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isToday)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            isSelected ? AppColors.mint : AppColors.indigoLight,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
