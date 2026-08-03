import 'package:flutter/material.dart';

import 'package:mnaspat_ps/core/constants/app_colors.dart';
import 'package:mnaspat_ps/models/islamic_calendar_model.dart';

class CalendarGrid extends StatelessWidget {
  final List<IslamicCalendarDayModel> days;
  final String lang;
  final void Function(IslamicCalendarDayModel day)? onDayTap;

  const CalendarGrid({
    super.key,
    required this.days,
    required this.lang,
    this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final weekDays = lang == 'ar'
        ? ['الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت']
        : ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Column(
      children: [
        Row(
          children: weekDays
              .map(
                (day) => Expanded(
              child: Center(
                child: Text(
                  day,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          )
              .toList(),
        ),

        const SizedBox(height: 10),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: days.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, index) {
            final day = days[index];

            return GestureDetector(
              onTap: () {
                if (onDayTap != null) {
                  onDayTap!(day);
                }
              },
              child: _DayCell(day: day),
            );
          },
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final IslamicCalendarDayModel day;

  const _DayCell({
    required this.day,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = day.isSelected;

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? AppColors.selectedDay : AppColors.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.gold : AppColors.border,
          width: isSelected ? 2 : 1.3,
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              day.gregorianDay.toString(),
              style: TextStyle(
                color: isSelected
                    ? AppColors.selectedDayText
                    : AppColors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          if (day.hasEvent)
            Positioned(
              bottom: 7,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.borderLight,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}