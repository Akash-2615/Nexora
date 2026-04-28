import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../models/event_model.dart';
import '../models/message_model.dart';
import '../core/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  FirebaseFirestore get db => _db;

  // ─── USERS ────────────────────────────────────────────────────────────────

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection(AppConstants.usersCol).doc(uid).get();
    return doc.exists ? UserModel.fromDoc(doc) : null;
  }

  Stream<UserModel?> userStream(String uid) {
    return _db
        .collection(AppConstants.usersCol)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromDoc(doc) : null);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection(AppConstants.usersCol).doc(uid).update(data);
  }

  Future<void> followUser(String myUid, String targetUid) async {
    final batch = _db.batch();
    batch.update(
      _db.collection(AppConstants.usersCol).doc(myUid),
      {'following': FieldValue.arrayUnion([targetUid])},
    );
    batch.update(
      _db.collection(AppConstants.usersCol).doc(targetUid),
      {'followers': FieldValue.arrayUnion([myUid])},
    );
    await batch.commit();
  }

  Future<void> unfollowUser(String myUid, String targetUid) async {
    final batch = _db.batch();
    batch.update(
      _db.collection(AppConstants.usersCol).doc(myUid),
      {'following': FieldValue.arrayRemove([targetUid])},
    );
    batch.update(
      _db.collection(AppConstants.usersCol).doc(targetUid),
      {'followers': FieldValue.arrayRemove([myUid])},
    );
    await batch.commit();
  }

  Future<List<UserModel>> searchUsers(String query) async {
    final q = await _db
        .collection(AppConstants.usersCol)
        .orderBy('username')
        .startAt([query.toLowerCase()])
        .endAt(['${query.toLowerCase()}\uf8ff'])
        .limit(20)
        .get();
    return q.docs.map((d) => UserModel.fromDoc(d)).toList();
  }

  // ─── POSTS ────────────────────────────────────────────────────────────────

  Stream<List<PostModel>> feedStream({DocumentSnapshot? lastDoc}) {
    Query q = _db
        .collection(AppConstants.postsCol)
        .orderBy('createdAt', descending: true)
        .limit(AppConstants.pageSize);
    if (lastDoc != null) q = q.startAfterDocument(lastDoc);
    return q.snapshots().map(
      (s) => s.docs.map((d) => PostModel.fromDoc(d)).toList(),
    );
  }

  Future<String> createPost(PostModel post) async {
    final ref = await _db
        .collection(AppConstants.postsCol)
        .add(post.toMap());
    await _db
        .collection(AppConstants.usersCol)
        .doc(post.authorId)
        .update({'postCount': FieldValue.increment(1)});
    return ref.id;
  }

  Future<void> deletePost(String postId, String authorId) async {
    await _db.collection(AppConstants.postsCol).doc(postId).delete();
    await _db
        .collection(AppConstants.usersCol)
        .doc(authorId)
        .update({'postCount': FieldValue.increment(-1)});
  }

  Future<void> toggleLike(String postId, String uid) async {
    final ref = _db.collection(AppConstants.postsCol).doc(postId);
    final doc = await ref.get();
    final likes = List<String>.from((doc.data()?['likes'] ?? []) as List);
    if (likes.contains(uid)) {
      await ref.update({'likes': FieldValue.arrayRemove([uid])});
    } else {
      await ref.update({'likes': FieldValue.arrayUnion([uid])});
    }
  }

  Future<String> addComment(CommentModel comment) async {
    final ref = await _db
        .collection(AppConstants.postsCol)
        .doc(comment.postId)
        .collection(AppConstants.commentsCol)
        .add(comment.toMap());
    await _db
        .collection(AppConstants.postsCol)
        .doc(comment.postId)
        .update({'commentCount': FieldValue.increment(1)});
    return ref.id;
  }

  Stream<List<CommentModel>> commentsStream(String postId) {
    return _db
        .collection(AppConstants.postsCol)
        .doc(postId)
        .collection(AppConstants.commentsCol)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((s) => s.docs.map((d) => CommentModel.fromDoc(d)).toList());
  }

  Future<List<PostModel>> getUserPosts(String uid) async {
    final q = await _db
        .collection(AppConstants.postsCol)
        .where('authorId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return q.docs.map((d) => PostModel.fromDoc(d)).toList();
  }

  // ─── EVENTS ───────────────────────────────────────────────────────────────

  Stream<List<EventModel>> eventsStream() {
    return _db
        .collection(AppConstants.eventsCol)
        .orderBy('startTime', descending: false)
        .where('startTime', isGreaterThan: Timestamp.now())
        .limit(30)
        .snapshots()
        .map((s) => s.docs.map((d) => EventModel.fromDoc(d)).toList());
  }

  Future<EventModel?> getEvent(String id) async {
    final doc = await _db.collection(AppConstants.eventsCol).doc(id).get();
    return doc.exists ? EventModel.fromDoc(doc) : null;
  }

  Future<String> createEvent(EventModel event) async {
    final ref = await _db
        .collection(AppConstants.eventsCol)
        .add(event.toMap());
    return ref.id;
  }

  Future<void> rsvpEvent(String eventId, String uid) async {
    final ref = _db.collection(AppConstants.eventsCol).doc(eventId);
    final doc = await ref.get();
    final attendees = List<String>.from((doc.data()?['attendees'] ?? []) as List);
    if (attendees.contains(uid)) {
      await ref.update({'attendees': FieldValue.arrayRemove([uid])});
    } else {
      await ref.update({'attendees': FieldValue.arrayUnion([uid])});
    }
  }

  Future<void> markInterested(String eventId, String uid) async {
    final ref = _db.collection(AppConstants.eventsCol).doc(eventId);
    final doc = await ref.get();
    final interested = List<String>.from((doc.data()?['interestedUsers'] ?? []) as List);
    if (interested.contains(uid)) {
      await ref.update({'interestedUsers': FieldValue.arrayRemove([uid])});
    } else {
      await ref.update({'interestedUsers': FieldValue.arrayUnion([uid])});
    }
  }

  // ─── CHAT ─────────────────────────────────────────────────────────────────

  Stream<List<ChatModel>> chatsStream(String uid) {
    return _db
        .collection(AppConstants.chatsCol)
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => ChatModel.fromDoc(d)).toList());
  }

  Future<String> getOrCreateChat(
      String myUid, String otherUid,
      Map<String, dynamic> myInfo, Map<String, dynamic> otherInfo) async {
    // Check if chat exists
    final q = await _db
        .collection(AppConstants.chatsCol)
        .where('participants', arrayContains: myUid)
        .get();

    for (final doc in q.docs) {
      final participants = List<String>.from(doc.data()['participants'] ?? []);
      if (participants.contains(otherUid)) return doc.id;
    }

    // Create new chat
    final ref = await _db.collection(AppConstants.chatsCol).add({
      'participants': [myUid, otherUid],
      'participantInfo': {myUid: myInfo, otherUid: otherInfo},
      'lastMessage': '',
      'lastSenderId': '',
      'lastMessageAt': FieldValue.serverTimestamp(),
      'unreadCount': {myUid: 0, otherUid: 0},
    });
    return ref.id;
  }

  Stream<List<MessageModel>> messagesStream(String chatId) {
    return _db
        .collection(AppConstants.chatsCol)
        .doc(chatId)
        .collection(AppConstants.messagesCol)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((s) => s.docs.map((d) => MessageModel.fromDoc(d)).toList());
  }

  Future<void> sendMessage(String chatId, MessageModel msg, String otherUid) async {
    final batch = _db.batch();
    final msgRef = _db
        .collection(AppConstants.chatsCol)
        .doc(chatId)
        .collection(AppConstants.messagesCol)
        .doc();
    batch.set(msgRef, msg.toMap());
    batch.update(_db.collection(AppConstants.chatsCol).doc(chatId), {
      'lastMessage': msg.content,
      'lastSenderId': msg.senderId,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'unreadCount.$otherUid': FieldValue.increment(1),
    });
    await batch.commit();
  }

  Future<void> markMessagesRead(String chatId, String uid) async {
    await _db.collection(AppConstants.chatsCol).doc(chatId).update({
      'unreadCount.$uid': 0,
    });
  }
}
