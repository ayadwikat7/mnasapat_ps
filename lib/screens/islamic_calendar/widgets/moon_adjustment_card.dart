import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class MoonAdjustmentCard extends StatelessWidget {
  final int adjustment;
  final String lang;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const MoonAdjustmentCard({
    super.key,
    required this.adjustment,
    required this.lang,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final title = lang == 'ar'
        ? 'تعديل رؤية الهلال'
        : 'Moon Sighting\nAdjustment';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
          width: 1.4,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.nightlight_round,
            color: AppColors.gold,
            size: 31,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 20,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          _CircleButton(
            icon: Icons.remove,
            onTap: onMinus,
          ),
          const SizedBox(width: 10),
          Container(
            width: 56,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              adjustment.toString(),
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          _CircleButton(
            icon: Icons.add,
            onTap: onPlus,
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.gold,
            width: 2,
          ),
        ),
        child: Icon(
          icon,
          color: AppColors.gold,
          size: 24,
        ),
      ),
    );
  }
}