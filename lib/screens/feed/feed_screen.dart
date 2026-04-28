import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme.dart';
import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/post_card.dart';
import '../../widgets/story_row.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            backgroundColor: AppColors.bgPrimary,
            floating: true,
            snap: true,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    gradient: AppColors.violetGrad,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.hub_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Text('Nexora',
                    style: TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 20)),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded,
                    color: AppColors.textSecond),
                onPressed: () => context.go('/home/search'),
              ),
              IconButton(
                icon: Stack(
                  children: [
                    const Icon(Icons.notifications_outlined,
                        color: AppColors.textSecond),
                    Positioned(
                      top: 0, right: 0,
                      child: Container(
                        width: 8, height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                onPressed: () {},
              ),
              const SizedBox(width: 4),
            ],
          ),

          // Stories row
          SliverToBoxAdapter(
            child: StoryRow(
              uid: auth.uid ?? '',
              user: auth.user,
            ),
          ),

          // Divider
          const SliverToBoxAdapter(
            child: Divider(color: AppColors.divider, height: 1),
          ),

          // Feed
          StreamBuilder<List<PostModel>>(
            stream: context.read<PostProvider>().feedStream,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _ShimmerPost(),
                    childCount: 4,
                  ),
                );
              }
              if (!snap.hasData || snap.data!.isEmpty) {
                return SliverToBoxAdapter(
                  child: _EmptyFeed(),
                );
              }
              final posts = snap.data!;
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => AnimationConfiguration.staggeredList(
                    position: i,
                    duration: const Duration(milliseconds: 375),
                    child: SlideAnimation(
                      verticalOffset: 40,
                      child: FadeInAnimation(
                        child: PostCard(
                          post: posts[i],
                          currentUid: auth.uid ?? '',
                        ),
                      ),
                    ),
                  ),
                  childCount: posts.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.dynamic_feed_rounded,
                color: AppColors.textMuted, size: 40),
          ),
          const SizedBox(height: 16),
          const Text(
            'No posts yet',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            'Be the first to post something in your community!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ).animate().fadeIn().slideY(begin: 0.2, end: 0),
    );
  }
}

class _ShimmerPost extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.card,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(radius: 20, backgroundColor: Colors.white),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        width: 120, height: 14, color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 6)),
                    Container(width: 80, height: 10, color: Colors.white),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
                width: double.infinity, height: 12, color: Colors.white,
                margin: const EdgeInsets.only(bottom: 6)),
            Container(
                width: 200, height: 12, color: Colors.white),
            const SizedBox(height: 14),
            Container(
                width: double.infinity, height: 180, color: Colors.white,
                decoration:
                    BoxDecoration(borderRadius: BorderRadius.circular(12))),
          ],
        ),
      ),
    );
  }
}
