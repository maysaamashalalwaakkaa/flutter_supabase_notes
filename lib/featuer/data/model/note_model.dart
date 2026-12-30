class NoteModel {
  final String id;
  final String title;
  final String content;
  final String userId;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime? updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.userId,
    this.imagePath,
    required this.createdAt,
    this.updatedAt,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      userId: json['uuid'],
      imagePath: json['image_path'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['update_at'] != null
          ? DateTime.parse(json['update_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'uuid': userId,
      'image_path': imagePath,
      'created_at': createdAt.toUtc().toIso8601String(),
      'update_at': updatedAt?.toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'title': title,
      'content': content,
      'uuid': userId,
      'image_path': imagePath,
    };
  }
}