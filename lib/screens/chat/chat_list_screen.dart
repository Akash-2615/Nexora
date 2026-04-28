import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/theme.dart';
import '../../models/message_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/event_provider.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final uid = auth.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('Messages',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.textSecond),
            onPressed: () {},
          ),
        ],
      ),
      body: StreamBuilder<List<ChatModel>>(
        stream: context.read<ChatProvider>().chatsStream(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.violet),
            );
          }

          final chats = snap.data ?? [];

          if (chats.isEmpty) {
            return _EmptyChats();
          }

          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (_, __) =>
                const Divider(color: AppColors.divider, height: 1, indent: 80),
            itemBuilder: (_, i) {
              final chat = chats[i];
              final otherUid = chat.getOtherUserId(uid);
              final otherInfo =
                  chat.participantInfo[otherUid] as Map<String, dynamic>? ?? {};
              final unread = chat.getUnread(uid);

              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                leading: Stack(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.violet,
                      backgroundImage:
                          (otherInfo['avatarUrl'] as String? ?? '').isNotEmpty
                              ? NetworkImage(otherInfo['avatarUrl'] as String)
                              : null,
                      child: (otherInfo['avatarUrl'] as String? ?? '').isEmpty
                          ? Text(
                              (otherInfo['displayName'] as String? ?? 'U')
                                  .substring(0, 1)
                                  .toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700),
                            )
                          : null,
                    ),
                    // Online indicator
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        width: 13, height: 13,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.bgPrimary, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        otherInfo['displayName'] as String? ?? 'User',
                        style: TextStyle(
                          fontWeight: unread > 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: AppColors.textPrimary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Text(
                      timeago.format(chat.lastMessageAt, locale: 'en_short'),
                      style: TextStyle(
                        fontSize: 11,
                        color: unread > 0
                            ? AppColors.violet
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                subtitle: Row(
                  children: [
                    Expanded(
                      child: Text(
                        chat.lastMessage.isEmpty
                            ? 'Start a conversation'
                            : chat.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: unread > 0
                              ? AppColors.textSecond
                              : AppColors.textMuted,
                          fontWeight: unread > 0
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (unread > 0)
                      Container(
                        width: 20, height: 20,
                        decoration: BoxDecoration(
                          gradient: AppColors.violetGrad,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            unread > 9 ? '9+' : '$unread',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
                onTap: () => context.go(
                  '/home/chat/${chat.id}',
                  extra: otherUid,
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: i * 60));
            },
          );
        },
      ),
    );
  }
}

class _EmptyChats extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded,
                color: AppColors.textMuted, size: 44),
          ),
          const SizedBox(height: 20),
          const Text(
            'No conversations yet',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            'Follow people and start chatting!',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ],
      ).animate().fadeIn(),
    );
  }
}
