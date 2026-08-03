class DailyGoodDeedModel {
  final int id;
  final String title;
  final String suggestion;
  final String category;
  final String relatedEventName;
  final String date;

  DailyGoodDeedModel({
    required this.id,
    required this.title,
    required this.suggestion,
    required this.category,
    required this.relatedEventName,
    required this.date,
  });

  factory DailyGoodDeedModel.fromJson(Map<String, dynamic> json) {
    return DailyGoodDeedModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      suggestion: json['suggestion'] ?? '',
      category: json['category'] ?? '',
      relatedEventName: json['relatedEventName'] ?? '',
      date: json['date'] ?? '',
    );
  }
} 