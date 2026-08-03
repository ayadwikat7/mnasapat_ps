import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class IslamicDateCard extends StatelessWidget {
  final int hijriDay;
  final String hijriMonthName;
  final int hijriYear;
  final String gregorianDate;
  final String lang;

  const IslamicDateCard({
    super.key,
    required this.hijriDay,
    required this.hijriMonthName,
    required this.hijriYear,
    required this.gregorianDate,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final yearLabel = lang == 'ar' ? 'هـ' : 'AH';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppColors.border,
          width: 1.4,
        ),
      ),
      child: Column(
        children: [
          Text(
            '$hijriDay $hijriMonthName $hijriYear $yearLabel',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 27,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            width: double.infinity,
            color: AppColors.border,
          ),
          const SizedBox(height: 18),
          Text(
            gregorianDate,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 18,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}