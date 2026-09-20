class Document {
  final int id;
  final String title;
  final String filename;
  final String path;
  final String type;
  final int size;
  final int? pages;
  final String status;
  final DateTime createdAt;
  final int userId;

  const Document({
    required this.id,
    required this.title,
    required this.filename,
    required this.path,
    required this.type,
    required this.size,
    this.pages,
    required this.status,
    required this.createdAt,
    required this.userId,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as int,
      title: json['title'] as String,
      filename: json['filename'] as String,
      path: json['path'] as String,
      type: json['type'] as String,
      size: json['size'] as int,
      pages: json['pages'] as int?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      userId: json['user_id'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'filename': filename,
      'path': path,
      'type': type,
      'size': size,
      'pages': pages,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'user_id': userId,
    };
  }
}