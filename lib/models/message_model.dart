import 'package:cloud_firestore/cloud_firestore.dart';
import 'constants.dart';

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String content;
  final String? imageUrl;
  final MessageStatus status;
  final DateTime createdAt;
  final bool isDeleted;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.content,
    this.imageUrl,
    this.status = MessageStatus.sent,
    required this.createdAt,
    this.isDeleted = false,
  });

  factory MessageModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      chatId: d['chatId'] ?? '',
      senderId: d['senderId'] ?? '',
      senderName: d['senderName'] ?? '',
      senderAvatar: d['senderAvatar'] ?? '',
      content: d['content'] ?? '',
      imageUrl: d['imageUrl'],
      status: MessageStatus.values.firstWhere(
        (e) => e.name == (d['status'] ?? 'sent'),
        orElse: () => MessageStatus.sent,
      ),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isDeleted: d['isDeleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'chatId': chatId,
    'senderId': senderId,
    'senderName': senderName,
    'senderAvatar': senderAvatar,
    'content': content,
    'imageUrl': imageUrl,
    'status': status.name,
    'createdAt': Timestamp.fromDate(createdAt),
    'isDeleted': isDeleted,
  };
}

class ChatModel {
  final String id;
  final List<String> participants;
  final Map<String, dynamic> participantInfo;
  final String lastMessage;
  final String lastSenderId;
  final DateTime lastMessageAt;
  final Map<String, int> unreadCount;

  const ChatModel({
    required this.id,
    required this.participants,
    this.participantInfo = const {},
    this.lastMessage = '',
    this.lastSenderId = '',
    required this.lastMessageAt,
    this.unreadCount = const {},
  });

  factory ChatModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ChatModel(
      id: doc.id,
      participants: List<String>.from(d['participants'] ?? []),
      participantInfo: Map<String, dynamic>.from(d['participantInfo'] ?? {}),
      lastMessage: d['lastMessage'] ?? '',
      lastSenderId: d['lastSenderId'] ?? '',
      lastMessageAt: (d['lastMessageAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      unreadCount: Map<String, int>.from(d['unreadCount'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() => {
    'participants': participants,
    'participantInfo': participantInfo,
    'lastMessage': lastMessage,
    'lastSenderId': lastSenderId,
    'lastMessageAt': Timestamp.fromDate(lastMessageAt),
    'unreadCount': unreadCount,
  };

  String getOtherUserId(String myUid) =>
      participants.firstWhere((id) => id != myUid, orElse: () => '');

  int getUnread(String uid) => unreadCount[uid] ?? 0;
}
