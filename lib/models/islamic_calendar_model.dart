class IslamicCalendarModel {
  final String lang;
  final String country;
  final String gregorianDate;
  final int hijriDay;
  final int hijriMonth;
  final String hijriMonthName;
  final int hijriYear;
  final int adjustment;
  final List<IslamicCalendarDayModel> days;
  final List<CalendarEventModel> events;

  IslamicCalendarModel({
    required this.lang,
    required this.country,
    required this.gregorianDate,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriMonthName,
    required this.hijriYear,
    required this.adjustment,
    required this.days,
    required this.events,
  });

  factory IslamicCalendarModel.fromJson(Map<String, dynamic> json) {
    return IslamicCalendarModel(
      lang: json['lang'] ?? 'en',
      country: json['country'] ?? '',
      gregorianDate: json['gregorianDate'] ?? '',
      hijriDay: json['hijriDay'] ?? 0,
      hijriMonth: json['hijriMonth'] ?? 0,
      hijriMonthName: json['hijriMonthName'] ?? '',
      hijriYear: json['hijriYear'] ?? 0,
      adjustment: json['adjustment'] ?? 0,
      days: (json['days'] as List<dynamic>? ?? [])
          .map((item) => IslamicCalendarDayModel.fromJson(item))
          .toList(),
      events: (json['events'] as List<dynamic>? ?? [])
          .map((item) => CalendarEventModel.fromJson(item))
          .toList(),
    );
  }
}

class IslamicCalendarDayModel {
  final int gregorianDay;
  final String gregorianDate;
  final int hijriDay;
  final int hijriMonth;
  final String hijriMonthName;
  final int hijriYear;
  final bool isSelected;
  final bool hasEvent;

  IslamicCalendarDayModel({
    required this.gregorianDay,
    required this.gregorianDate,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriMonthName,
    required this.hijriYear,
    required this.isSelected,
    required this.hasEvent,
  });

  factory IslamicCalendarDayModel.fromJson(Map<String, dynamic> json) {
    return IslamicCalendarDayModel(
      gregorianDay: json['gregorianDay'] ?? 0,
      gregorianDate: json['gregorianDate'] ?? '',
      hijriDay: json['hijriDay'] ?? 0,
      hijriMonth: json['hijriMonth'] ?? 0,
      hijriMonthName: json['hijriMonthName'] ?? '',
      hijriYear: json['hijriYear'] ?? 0,
      isSelected: json['isSelected'] ?? false,
      hasEvent: json['hasEvent'] ?? json['hasHoliday'] ?? false,
    );
  }
}

class CalendarEventModel {
  final int id;
  final String name;
  final int? hijriDay;
  final int? hijriMonth;
  final int? hijriYear;
  final String hijriMonthName;
  final String gregorianStartDate;
  final String gregorianEndDate;
  final String status;
  final String statusText;
  final String sourceName;
  final String imageUrl;
  final String category;
  final String description;

  CalendarEventModel({
    required this.id,
    required this.name,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYear,
    required this.hijriMonthName,
    required this.gregorianStartDate,
    required this.gregorianEndDate,
    required this.status,
    required this.statusText,
    required this.sourceName,
    required this.imageUrl,
    required this.category,
    required this.description,
  });

  factory CalendarEventModel.fromJson(Map<String, dynamic> json) {
    return CalendarEventModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      hijriDay: json['hijriDay'],
      hijriMonth: json['hijriMonth'],
      hijriYear: json['hijriYear'],
      hijriMonthName: json['hijriMonthName'] ?? '',
      gregorianStartDate: json['gregorianStartDate'] ?? '',
      gregorianEndDate: json['gregorianEndDate'] ?? '',
      status: json['status'] ?? '',
      statusText: json['statusText'] ?? '',
      sourceName: json['sourceName'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

class CalendarEventDetailsModel {
  final int id;
  final String name;
  final int? hijriDay;
  final int? hijriMonth;
  final int? hijriYear;
  final String hijriMonthName;
  final String gregorianStartDate;
  final String gregorianEndDate;
  final String status;
  final String statusText;
  final String sourceName;
  final String sourceUrl;
  final String description;
  final String details;
  final String imageUrl;
  final String category;

  CalendarEventDetailsModel({
    required this.id,
    required this.name,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYear,
    required this.hijriMonthName,
    required this.gregorianStartDate,
    required this.gregorianEndDate,
    required this.status,
    required this.statusText,
    required this.sourceName,
    required this.sourceUrl,
    required this.description,
    required this.details,
    required this.imageUrl,
    required this.category,
  });

  factory CalendarEventDetailsModel.fromJson(Map<String, dynamic> json) {
    return CalendarEventDetailsModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      hijriDay: json['hijriDay'],
      hijriMonth: json['hijriMonth'],
      hijriYear: json['hijriYear'],
      hijriMonthName: json['hijriMonthName'] ?? '',
      gregorianStartDate: json['gregorianStartDate'] ?? '',
      gregorianEndDate: json['gregorianEndDate'] ?? '',
      status: json['status'] ?? '',
      statusText: json['statusText'] ?? '',
      sourceName: json['sourceName'] ?? '',
      sourceUrl: json['sourceUrl'] ?? '',
      description: json['description'] ?? '',
      details: json['details'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      category: json['category'] ?? '',
    );
  }
}