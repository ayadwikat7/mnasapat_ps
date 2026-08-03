import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class SelectedDateCard extends StatelessWidget {
  final String gregorianDate;
  final int hijriDay;
  final String hijriMonthName;
  final int hijriYear;
  final String lang;

  const SelectedDateCard({
    super.key,
    required this.gregorianDate,
    required this.hijriDay,
    required this.hijriMonthName,
    required this.hijriYear,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final yearLabel = lang == 'ar' ? 'هـ' : 'AH';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            gregorianDate,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$hijriDay $hijriMonthName $hijriYear $yearLabel',
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 18,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}