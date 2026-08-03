import 'package:flutter/material.dart';

import 'package:mnaspat_ps/core/constants/app_colors.dart';
import 'package:mnaspat_ps/models/islamic_calendar_model.dart';
import 'package:mnaspat_ps/screens/daily_good_deed/DailyGoodDeedScreen.dart';
import 'package:mnaspat_ps/services/islamic_calendar_service.dart';

import 'widgets/calendar_grid.dart';
import 'widgets/EventsSection.dart';
import 'widgets/islamic_date_card.dart';
import 'widgets/moon_adjustment_card.dart';
import 'widgets/selected_date_card.dart';

class IslamicCalendarScreen extends StatefulWidget {
  final DateTime initialDate;
  final String initialLang;

  const IslamicCalendarScreen({
    super.key,
    required this.initialDate,
    this.initialLang = 'ar',
  });

  @override
  State<IslamicCalendarScreen> createState() => _IslamicCalendarScreenState();
}

class _IslamicCalendarScreenState extends State<IslamicCalendarScreen> {
  final IslamicCalendarService _service = IslamicCalendarService();

  IslamicCalendarModel? _calendar;
  bool _isLoading = true;
  String? _errorMessage;

  int _adjustment = 0;
  late String _lang;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _lang = widget.initialLang;
    _initializePage();
  }

  Future<void> _initializePage() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await _service.ensureNextYearEvents();
    await _loadCalendar();
  }

  Future<void> _loadCalendar() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _service.getIslamicCalendar(
        date: _selectedDate,
        adjustment: _adjustment,
        lang: _lang,
      );

      if (!mounted) return;

      setState(() {
        _calendar = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _lang == 'ar'
            ? 'تعذر تحميل التقويم'
            : 'Failed to load calendar';
        _isLoading = false;
      });
    }
  }

  void _increaseAdjustment() {
    if (_adjustment >= 1) return;

    setState(() {
      _adjustment++;
    });

    _loadCalendar();
  }

  void _decreaseAdjustment() {
    if (_adjustment <= -1) return;

    setState(() {
      _adjustment--;
    });

    _loadCalendar();
  }

  void _toggleLanguage() {
    setState(() {
      _lang = _lang == 'ar' ? 'en' : 'ar';
    });

    _loadCalendar();
  }

  void _onDayTap(IslamicCalendarDayModel day) {
    setState(() {
      _selectedDate = DateTime.parse(day.gregorianDate);
    });

    _loadCalendar();
  }

  void _openDailyGoodDeedScreen() {
    final goodDeedDate = DateTime(
      _selectedDate.year + 1,
      _selectedDate.month,
      _selectedDate.day,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DailyGoodDeedScreen(
          date: goodDeedDate,
          lang: _lang,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = _lang == 'ar';

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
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

    final calendar = _calendar;

    if (calendar == null) {
      return const SizedBox();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            lang: _lang,
            onLanguageTap: _toggleLanguage,
          ),

          const SizedBox(height: 30),

          IslamicDateCard(
            hijriDay: calendar.hijriDay,
            hijriMonthName: calendar.hijriMonthName,
            hijriYear: calendar.hijriYear,
            gregorianDate: calendar.gregorianDate,
            lang: _lang,
          ),

          const SizedBox(height: 22),

          MoonAdjustmentCard(
            adjustment: _adjustment,
            lang: _lang,
            onMinus: _decreaseAdjustment,
            onPlus: _increaseAdjustment,
          ),

          const SizedBox(height: 18),

          _GoodDeedEntryCard(
            lang: _lang,
            onTap: _openDailyGoodDeedScreen,
          ),

          const SizedBox(height: 26),

          CalendarGrid(
            days: calendar.days,
            lang: _lang,
            onDayTap: _onDayTap,
          ),

          const SizedBox(height: 24),

          SelectedDateCard(
            gregorianDate: calendar.gregorianDate,
            hijriDay: calendar.hijriDay,
            hijriMonthName: calendar.hijriMonthName,
            hijriYear: calendar.hijriYear,
            lang: _lang,
          ),

          const SizedBox(height: 30),

          EventsSection(
            events: calendar.events,
            lang: _lang,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String lang;
  final VoidCallback onLanguageTap;

  const _Header({
    required this.lang,
    required this.onLanguageTap,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = lang == 'ar';
    final title = isArabic ? 'مناسبات فلسطين' : 'Palestine Events';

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
            '$title 📅',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        TextButton(
          onPressed: onLanguageTap,
          child: Text(
            isArabic ? 'EN' : 'AR',
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _GoodDeedEntryCard extends StatelessWidget {
  final String lang;
  final VoidCallback onTap;

  const _GoodDeedEntryCard({
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = lang == 'ar';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppColors.border,
            width: 1.3,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: AppColors.gold,
                  width: 1.2,
                ),
              ),
              child: const Icon(
                Icons.volunteer_activism_outlined,
                color: AppColors.gold,
                size: 30,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic
                        ? 'دلّني على عمل خير اليوم'
                        : 'Good Deed of the Day',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    isArabic
                        ? 'اقتراح بسيط حسب المناسبة أو اليوم'
                        : 'A simple suggestion based on today or the occasion',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.gold,
              size: 17,
            ),
          ],
        ),
      ),
    );
  }
}