import 'package:cloud_firestore/cloud_firestore.dart';
import 'constants.dart';

class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final String authorUsername;
  final String content;
  final List<String> imageUrls;
  final String category;
  final List<String> tags;
  final List<String> likes;
  final int commentCount;
  final int shareCount;
  final PostType type;
  final bool isAnonymous;
  final DateTime createdAt;
  final DateTime? editedAt;

  const PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.authorUsername,
    required this.content,
    this.imageUrls = const [],
    this.category = 'General',
    this.tags = const [],
    this.likes = const [],
    this.commentCount = 0,
    this.shareCount = 0,
    this.type = PostType.text,
    this.isAnonymous = false,
    required this.createdAt,
    this.editedAt,
  });

  factory PostModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? '',
      authorAvatar: data['authorAvatar'] ?? '',
      authorUsername: data['authorUsername'] ?? '',
      content: data['content'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      category: data['category'] ?? 'General',
      tags: List<String>.from(data['tags'] ?? []),
      likes: List<String>.from(data['likes'] ?? []),
      commentCount: data['commentCount'] ?? 0,
      shareCount: data['shareCount'] ?? 0,
      type: PostType.values.firstWhere(
        (e) => e.name == (data['type'] ?? 'text'),
        orElse: () => PostType.text,
      ),
      isAnonymous: data['isAnonymous'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      editedAt: (data['editedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'authorId': authorId,
    'authorName': authorName,
    'authorAvatar': authorAvatar,
    'authorUsername': authorUsername,
    'content': content,
    'imageUrls': imageUrls,
    'category': category,
    'tags': tags,
    'likes': likes,
    'commentCount': commentCount,
    'shareCount': shareCount,
    'type': type.name,
    'isAnonymous': isAnonymous,
    'createdAt': Timestamp.fromDate(createdAt),
    'editedAt': editedAt != null ? Timestamp.fromDate(editedAt!) : null,
  };

  bool isLikedBy(String uid) => likes.contains(uid);
  int get likeCount => likes.length;
}

class CommentModel {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final String content;
  final List<String> likes;
  final DateTime createdAt;

  const CommentModel({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.content,
    this.likes = const [],
    required this.createdAt,
  });

  factory CommentModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CommentModel(
      id: doc.id,
      postId: data['postId'] ?? '',
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? '',
      authorAvatar: data['authorAvatar'] ?? '',
      content: data['content'] ?? '',
      likes: List<String>.from(data['likes'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'postId': postId,
    'authorId': authorId,
    'authorName': authorName,
    'authorAvatar': authorAvatar,
    'content': content,
    'likes': likes,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
