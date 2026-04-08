class LessonModel {
  final String id;
  final String title;
  final String description;
  final String topic;
  final String level;
  final int durationMinutes;
  final String content;
  final bool isPublished;

  LessonModel({
    required this.id,
    required this.title,
    required this.description,
    required this.topic,
    required this.level,
    required this.durationMinutes,
    required this.content,
    required this.isPublished,
  });

  factory LessonModel.fromMap(String id, Map<String, dynamic> map) {
    return LessonModel(
      id: id,
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      topic: (map['topic'] ?? '').toString(),
      level: (map['level'] ?? '').toString(),
      durationMinutes: ((map['durationMinutes'] ?? 0) as num).toInt(),
      content: (map['content'] ?? '').toString(),
      isPublished: (map['isPublished'] ?? false) == true,
    );
  }
}
