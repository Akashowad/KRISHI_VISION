class Comment {
  final String userId;
  final String authorName;
  final String content;
  final DateTime createdAt;

  Comment({
    required this.userId,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      userId: json['user_id'] ?? '',
      authorName: json['author_name'] ?? 'Anonymous',
      content: json['content'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }
}

class PostModel {
  final String id;
  final String userId;
  final String authorName;
  final String content;
  final String? imageUrl;
  final String? cropType;
  final DateTime createdAt;
  final int likesCount;
  final List<Comment> comments;
  bool isLikedByMe;

  PostModel({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.content,
    this.imageUrl,
    this.cropType,
    required this.createdAt,
    required this.likesCount,
    required this.comments,
    this.isLikedByMe = false,
  });

  factory PostModel.fromJson(Map<String, dynamic> json, {String? currentUserId}) {
    // Determine if the current user liked this post (requires backend support or passing from frontend)
    bool liked = false; 

    return PostModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      authorName: json['author_name'] ?? 'Anonymous',
      content: json['content'] ?? '',
      imageUrl: json['image_url'],
      cropType: json['crop_type'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      likesCount: json['likes_count'] ?? 0,
      comments: (json['comments'] as List<dynamic>?)
          ?.map((e) => Comment.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      isLikedByMe: liked,
    );
  }
}
