import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../core/theme.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final String currentUid;

  const PostCard({super.key, required this.post, required this.currentUid});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartCtrl;
  bool _showComments = false;
  final _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _heartCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
  }

  @override
  void dispose() {
    _heartCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  void _toggleLike() {
    _heartCtrl.forward().then((_) => _heartCtrl.reverse());
    context.read<PostProvider>().toggleLike(widget.post.id, widget.currentUid);
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final isLiked = post.isLikedBy(widget.currentUid);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author row
            Row(
              children: [
                GestureDetector(
                  onTap: () =>
                      context.go('/home/profile/${post.authorId}'),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.violet,
                    backgroundImage: post.authorAvatar.isNotEmpty
                        ? CachedNetworkImageProvider(post.authorAvatar)
                        : null,
                    child: post.authorAvatar.isEmpty
                        ? Text(
                            post.isAnonymous
                                ? '?'
                                : post.authorName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14),
                      ),
                      Text(
                        timeago.format(post.createdAt),
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                // Category badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.divider, width: 0.5),
                  ),
                  child: Text(
                    post.category,
                    style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.more_horiz_rounded,
                    color: AppColors.textMuted, size: 20),
              ],
            ),

            const SizedBox(height: 12),

            // Content
            if (post.content.isNotEmpty)
              Text(
                post.content,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    height: 1.55),
              ),

            // Tags
            if (post.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: post.tags
                    .map((t) => Text('#$t',
                        style: const TextStyle(
                            color: AppColors.violetLight,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)))
                    .toList(),
              ),
            ],

            // Images
            if (post.imageUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: post.imageUrls.length == 1
                    ? CachedNetworkImage(
                        imageUrl: post.imageUrls[0],
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          height: 200,
                          color: AppColors.surface,
                        ),
                        errorWidget: (_, __, ___) => Container(
                          height: 200,
                          color: AppColors.surface,
                          child: const Icon(Icons.broken_image_outlined,
                              color: AppColors.textMuted),
                        ),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: post.imageUrls.length == 2
                              ? 2
                              : 3,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 4,
                        ),
                        itemCount: post.imageUrls.length,
                        itemBuilder: (_, i) => CachedNetworkImage(
                          imageUrl: post.imageUrls[i],
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ],

            const SizedBox(height: 14),

            // Action bar
            Row(
              children: [
                // Like
                GestureDetector(
                  onTap: _toggleLike,
                  child: Row(
                    children: [
                      ScaleTransition(
                        scale: Tween<double>(begin: 1, end: 1.3)
                            .animate(CurvedAnimation(
                                parent: _heartCtrl,
                                curve: Curves.easeInOut)),
                        child: Icon(
                          isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isLiked
                              ? AppColors.pink
                              : AppColors.textMuted,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${post.likeCount}',
                        style: TextStyle(
                            color: isLiked
                                ? AppColors.pink
                                : AppColors.textMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 20),

                // Comments
                GestureDetector(
                  onTap: () =>
                      setState(() => _showComments = !_showComments),
                  child: Row(
                    children: [
                      const Icon(Icons.chat_bubble_outline_rounded,
                          color: AppColors.textMuted, size: 20),
                      const SizedBox(width: 5),
                      Text(
                        '${post.commentCount}',
                        style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 20),

                // Share
                const Icon(Icons.share_outlined,
                    color: AppColors.textMuted, size: 20),

                const Spacer(),

                // Bookmark
                const Icon(Icons.bookmark_border_rounded,
                    color: AppColors.textMuted, size: 20),
              ],
            ),

            // Comment section
            if (_showComments) ...[
              const SizedBox(height: 14),
              const Divider(color: AppColors.divider, height: 1),
              const SizedBox(height: 12),
              _CommentsSection(
                  postId: post.id,
                  currentUid: widget.currentUid),
            ],
          ],
        ),
      ),
    );
  }
}

class _CommentsSection extends StatelessWidget {
  final String postId;
  final String currentUid;

  const _CommentsSection({
    required this.postId,
    required this.currentUid,
  });

  @override
  Widget build(BuildContext context) {
    final commentCtrl = TextEditingController();
    return StreamBuilder<List<CommentModel>>(
      stream: context.read<PostProvider>().commentsStream(postId),
      builder: (context, snap) {
        final comments = snap.data ?? [];
        return Column(
          children: [
            ...comments.take(3).map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.violet,
                        backgroundImage: c.authorAvatar.isNotEmpty
                            ? CachedNetworkImageProvider(c.authorAvatar)
                            : null,
                        child: c.authorAvatar.isEmpty
                            ? Text(
                                c.authorName.substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 11),
                              )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${c.authorName} ',
                                    style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13),
                                  ),
                                  TextSpan(
                                    text: c.content,
                                    style: const TextStyle(
                                        color: AppColors.textSecond,
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              timeago.format(c.createdAt),
                              style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
            // Add comment
            Row(
              children: [
                const CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.violet,
                  child: Icon(Icons.person_rounded,
                      color: Colors.white, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: commentCtrl,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'Add a comment...',
                      hintStyle: TextStyle(
                          color: AppColors.textHint, fontSize: 13),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    onSubmitted: (text) async {
                      if (text.trim().isEmpty) return;
                      // handled via provider in parent
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded,
                      color: AppColors.violet, size: 18),
                  onPressed: () async {
                    if (commentCtrl.text.trim().isEmpty) return;
                    // would post comment
                    commentCtrl.clear();
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
