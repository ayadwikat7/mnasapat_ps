import 'package:flutter/material.dart';

import 'package:mnaspat_ps/core/constants/app_colors.dart';
import 'package:mnaspat_ps/models/islamic_calendar_model.dart';
import 'package:mnaspat_ps/screens/islamic_calendar/widgets/event_shares_bottom_sheet.dart';
import 'package:mnaspat_ps/services/islamic_calendar_service.dart';

class EventDetailsScreen extends StatefulWidget {
  final int eventId;
  final String lang;

  const EventDetailsScreen({
    super.key,
    required this.eventId,
    required this.lang,
  });

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final IslamicCalendarService _service = IslamicCalendarService();

  CalendarEventDetailsModel? _event;
  bool _isLoading = true;
  String? _errorMessage;

  bool get _isArabic => widget.lang == 'ar';

  @override
  void initState() {
    super.initState();
    _loadEventDetails();
  }

  Future<void> _loadEventDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _service.getEventDetails(
        eventId: widget.eventId,
        lang: widget.lang,
      );

      if (!mounted) return;

      setState(() {
        _event = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _isArabic
            ? 'تعذر تحميل تفاصيل المناسبة'
            : 'Failed to load event details';
        _isLoading = false;
      });
    }
  }

  void _openSharesBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EventSharesBottomSheet(
        eventId: widget.eventId,
        lang: widget.lang,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.primaryDark,
        body: SafeArea(
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.gold,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 18,
            ),
          ),
        ),
      );
    }

    final event = _event;

    if (event == null) {
      return const SizedBox();
    }

    final imageUrl = _service.getFullImageUrl(event.imageUrl);

    final hijriText = event.hijriDay != null &&
        event.hijriYear != null &&
        event.hijriMonthName.isNotEmpty
        ? '${event.hijriDay} ${event.hijriMonthName} ${event.hijriYear}'
        : '';

    final gregorianText = event.gregorianEndDate.isNotEmpty &&
        event.gregorianEndDate != event.gregorianStartDate
        ? '${event.gregorianStartDate} - ${event.gregorianEndDate}'
        : event.gregorianStartDate;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DetailsHeader(
            title: _isArabic ? 'تفاصيل المناسبة' : 'Event Details',
          ),

          const SizedBox(height: 18),

          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Container(
              height: 220,
              width: double.infinity,
              color: AppColors.cardDark,
              child: imageUrl.isEmpty
                  ? const Center(
                child: Icon(
                  Icons.event_available,
                  color: AppColors.gold,
                  size: 70,
                ),
              )
                  : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.gold,
                      size: 65,
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            event.name,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 27,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
          ),

          const SizedBox(height: 14),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (event.category.isNotEmpty)
                _InfoChip(
                  icon: Icons.category_outlined,
                  text: event.category,
                ),
              if (event.statusText.isNotEmpty)
                _InfoChip(
                  icon: Icons.verified_outlined,
                  text: event.statusText,
                ),
              if (gregorianText.isNotEmpty)
                _InfoChip(
                  icon: Icons.calendar_today_outlined,
                  text: gregorianText,
                ),
              if (hijriText.isNotEmpty)
                _InfoChip(
                  icon: Icons.nightlight_round,
                  text: hijriText,
                ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _openSharesBottomSheet,
              icon: const Icon(
                Icons.add_photo_alternate_outlined,
                size: 22,
              ),
              label: Text(
                _isArabic ? 'شاركنا فعالياتك' : 'Share Your Activities',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.primaryDark,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          if (event.description.isNotEmpty) ...[
            const SizedBox(height: 22),
            _SectionCard(
              title: _isArabic ? 'نبذة مختصرة' : 'Summary',
              text: event.description,
            ),
          ],

          if (event.details.isNotEmpty) ...[
            const SizedBox(height: 16),
            _SectionCard(
              title: _isArabic ? 'معلومات تفصيلية' : 'Details',
              text: event.details,
            ),
          ],

          if (event.sourceName.isNotEmpty) ...[
            const SizedBox(height: 16),
            _SectionCard(
              title: _isArabic ? 'المصدر' : 'Source',
              text: event.sourceName,
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailsHeader extends StatelessWidget {
  final String title;

  const _DetailsHeader({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.gold,
            size: 30,
          ),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppColors.gold,
            size: 18,
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String text;

  const _SectionCard({
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}