import 'dart:io';
import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../core/constants.dart';

class PostProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();
  final StorageService _storage = StorageService();

  List<PostModel> _posts = [];
  bool _loading = false;
  String? _error;

  List<PostModel> get posts => _posts;
  bool get loading => _loading;
  String? get error => _error;

  Stream<List<PostModel>> get feedStream => _db.feedStream();

  Future<bool> createPost({
    required UserModel author,
    required String content,
    required String category,
    List<String> tags = const [],
    List<File> images = const [],
    bool isAnonymous = false,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final post = PostModel(
        id: '',
        authorId: author.uid,
        authorName: isAnonymous ? 'Anonymous' : author.displayName,
        authorAvatar: isAnonymous ? '' : author.avatarUrl,
        authorUsername: isAnonymous ? 'anonymous' : author.username,
        content: content,
        category: category,
        tags: tags,
        isAnonymous: isAnonymous,
        createdAt: DateTime.now(),
      );

      final postId = await _db.createPost(post);

      if (images.isNotEmpty) {
        final urls = await _storage.uploadPostImages(images, postId);
        await _db.db.collection(AppConstants.postsCol).doc(postId)
            .update({'imageUrls': urls});
      }
      return true;
    } catch (e) {
      _error = 'Failed to create post.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> toggleLike(String postId, String uid) async {
    await _db.toggleLike(postId, uid);
  }

  Future<void> deletePost(String postId, String authorId) async {
    await _db.deletePost(postId, authorId);
  }

  Future<void> addComment(
      String postId, UserModel author, String content) async {
    final comment = CommentModel(
      id: '',
      postId: postId,
      authorId: author.uid,
      authorName: author.displayName,
      authorAvatar: author.avatarUrl,
      content: content,
      createdAt: DateTime.now(),
    );
    await _db.addComment(comment);
  }

  Stream<List<CommentModel>> commentsStream(String postId) =>
      _db.commentsStream(postId);

  Future<List<PostModel>> getUserPosts(String uid) =>
      _db.getUserPosts(uid);
}
