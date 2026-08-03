import 'package:flutter/material.dart';

import 'package:mnaspat_ps/core/constants/app_colors.dart';
import 'package:mnaspat_ps/models/islamic_calendar_model.dart';
import 'package:mnaspat_ps/screens/daily_good_deed/DailyGoodDeedScreen.dart';
import 'package:mnaspat_ps/screens/islamic_calendar/event_details_screen.dart';
import 'package:mnaspat_ps/services/islamic_calendar_service.dart';

class EventsSection extends StatelessWidget {
  final List<CalendarEventModel> events;
  final String lang;

  EventsSection({
    super.key,
    required this.events,
    required this.lang,
  });

  final IslamicCalendarService _service = IslamicCalendarService();

  bool get _isArabic => lang == 'ar';

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const SizedBox();
    }

    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isArabic ? 'مناسبات هذا اليوم' : 'Events of This Day',
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          ...events.map(
                (event) => _EventCard(
              event: event,
              lang: lang,
              service: _service,
            ),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final CalendarEventModel event;
  final String lang;
  final IslamicCalendarService service;

  const _EventCard({
    required this.event,
    required this.lang,
    required this.service,
  });

  bool get _isArabic => lang == 'ar';

  void _openEventDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailsScreen(
          eventId: event.id,
          lang: lang,
        ),
      ),
    );
  }

  void _openDailyGoodDeed(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DailyGoodDeedScreen(
          eventId: event.id,
          lang: lang,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = service.getFullImageUrl(event.imageUrl);

    final hijriText = event.hijriDay != null &&
        event.hijriYear != null &&
        event.hijriMonthName.isNotEmpty
        ? '${event.hijriDay} ${event.hijriMonthName} ${event.hijriYear}'
        : '';

    final gregorianText = event.gregorianEndDate.isNotEmpty &&
        event.gregorianEndDate != event.gregorianStartDate
        ? '${event.gregorianStartDate} - ${event.gregorianEndDate}'
        : event.gregorianStartDate;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.border,
          width: 1.3,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _openEventDetails(context),
              child: SizedBox(
                height: 160,
                width: double.infinity,
                child: imageUrl.isEmpty
                    ? Container(
                  color: AppColors.primary,
                  child: const Center(
                    child: Icon(
                      Icons.event_available,
                      color: AppColors.gold,
                      size: 58,
                    ),
                  ),
                )
                    : Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.primary,
                      child: const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.gold,
                          size: 58,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => _openEventDetails(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.name,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.event_available,
                          color: AppColors.gold,
                          size: 24,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  if (hijriText.isNotEmpty)
                    Text(
                      hijriText,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: AppColors.gold,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          gregorianText,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (event.statusText.isNotEmpty)
                        Text(
                          event.statusText,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),

                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      event.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openEventDetails(context),
                          icon: const Icon(
                            Icons.info_outline,
                            size: 19,
                          ),
                          label: Text(
                            _isArabic ? 'التفاصيل' : 'Details',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.gold,
                            side: const BorderSide(
                              color: AppColors.gold,
                              width: 1.1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openDailyGoodDeed(context),
                          icon: const Icon(
                            Icons.volunteer_activism_outlined,
                            size: 19,
                          ),
                          label: Text(
                            _isArabic ? 'عمل خير' : 'Good Deed',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: AppColors.primaryDark,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}