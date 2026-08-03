class AiGoodDeedModel {
  final String title;
  final String mainSuggestion;
  final String quickAction;
  final String mediumAction;
  final String impactAction;
  final String encouragementMessage;
  final String relatedEventName;
  final String category;
  final String date;

  AiGoodDeedModel({
    required this.title,
    required this.mainSuggestion,
    required this.quickAction,
    required this.mediumAction,
    required this.impactAction,
    required this.encouragementMessage,
    required this.relatedEventName,
    required this.category,
    required this.date,
  });

  factory AiGoodDeedModel.fromJson(Map<String, dynamic> json) {
    return AiGoodDeedModel(
      title: json['title'] ?? '',
      mainSuggestion: json['mainSuggestion'] ?? '',
      quickAction: json['quickAction'] ?? '',
      mediumAction: json['mediumAction'] ?? '',
      impactAction: json['impactAction'] ?? '',
      encouragementMessage: json['encouragementMessage'] ?? '',
      relatedEventName: json['relatedEventName'] ?? '',
      category: json['category'] ?? '',
      date: json['date'] ?? '',
    );
  }
}