class Post {
  final int? id;
  final String title;
  final String content;
  final String? imagePath;
  final int? categoryId;
  final DateTime createdAt;

  const Post({
    this.id,
    required this.title,
    required this.content,
    this.imagePath,
    this.categoryId,
    required this.createdAt,
  });

  Post copyWith({
    int? id,
    String? title,
    String? content,
    String? imagePath,
    int? categoryId,
    DateTime? createdAt,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      imagePath: imagePath ?? this.imagePath,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'imagePath': imagePath,
      'categoryId': categoryId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Post.fromMap(Map<String, dynamic> map) {
    return Post(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      imagePath: map['imagePath'] as String?,
      categoryId: map['categoryId'] as int?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
