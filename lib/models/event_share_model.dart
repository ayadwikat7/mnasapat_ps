class EventShareModel {
  final int id;
  final int islamicEventId;
  final String userName;
  final String text;
  final String imageUrl;
  final String createdAt;

  EventShareModel({
    required this.id,
    required this.islamicEventId,
    required this.userName,
    required this.text,
    required this.imageUrl,
    required this.createdAt,
  });

  factory EventShareModel.fromJson(Map<String, dynamic> json) {
    return EventShareModel(
      id: json['id'] ?? 0,
      islamicEventId: json['islamicEventId'] ?? 0,
      userName: json['userName'] ?? '',
      text: json['text'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}