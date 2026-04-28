import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/user_model.dart';

class StoryRow extends StatelessWidget {
  final String uid;
  final UserModel? user;

  const StoryRow({super.key, required this.uid, this.user});

  @override
  Widget build(BuildContext context) {
    // Placeholder story data
    final stories = [
      _StoryData(name: 'Your Story', isMe: true, hasNew: false),
      _StoryData(name: 'Alex', hasNew: true),
      _StoryData(name: 'Priya', hasNew: true),
      _StoryData(name: 'Jordan', hasNew: false),
      _StoryData(name: 'Morgan', hasNew: true),
      _StoryData(name: 'Taylor', hasNew: false),
    ];

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: stories.length,
        itemBuilder: (_, i) {
          final s = stories[i];
          return GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.only(right: 14),
              child: Column(
                children: [
                  // Ring
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: s.hasNew
                          ? const LinearGradient(
                              colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      border: !s.hasNew
                          ? Border.all(color: AppColors.divider, width: 1.5)
                          : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2.5),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.bgPrimary,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: CircleAvatar(
                            backgroundColor: AppColors.violet,
                            child: s.isMe
                                ? const Icon(Icons.add_rounded,
                                    color: Colors.white, size: 22)
                                : Text(
                                    s.name.substring(0, 1),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.isMe ? 'Your Story' : s.name,
                    style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StoryData {
  final String name;
  final bool isMe;
  final bool hasNew;
  _StoryData({required this.name, this.isMe = false, required this.hasNew});
}
