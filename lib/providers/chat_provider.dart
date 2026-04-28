import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class ChatProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();

  Stream<List<ChatModel>> chatsStream(String uid) => _db.chatsStream(uid);

  Stream<List<MessageModel>> messagesStream(String chatId) =>
      _db.messagesStream(chatId);

  Future<String> getOrCreateChat(
    String myUid,
    String otherUid,
    Map<String, dynamic> myInfo,
    Map<String, dynamic> otherInfo,
  ) =>
      _db.getOrCreateChat(myUid, otherUid, myInfo, otherInfo);

  Future<void> sendMessage({
    required String chatId,
    required UserModel sender,
    required String content,
    required String otherUid,
    String? imageUrl,
  }) async {
    final msg = MessageModel(
      id: '',
      chatId: chatId,
      senderId: sender.uid,
      senderName: sender.displayName,
      senderAvatar: sender.avatarUrl,
      content: content,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );
    await _db.sendMessage(chatId, msg, otherUid);
  }

  Future<void> markRead(String chatId, String uid) =>
      _db.markMessagesRead(chatId, uid);
}
