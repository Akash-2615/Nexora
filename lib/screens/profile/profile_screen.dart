import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/user_model.dart';
import '../../models/post_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/post_card.dart';
import '../../widgets/custom_button.dart';
import '../../providers/chat_provider.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;
  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  UserModel? _user;
  List<PostModel> _posts = [];
  bool _loading = true;
  bool _updatingAvatar = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final db = FirestoreService();
    final user = await db.getUser(widget.userId);
    final posts = await context.read<PostProvider>().getUserPosts(widget.userId);
    if (mounted) {
      setState(() {
        _user = user;
        _posts = posts;
        _loading = false;
      });
    }
  }

  bool get _isMyProfile =>
      context.read<AuthProvider>().uid == widget.userId;

  Future<void> _updateAvatar() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null || !mounted) return;
    setState(() => _updatingAvatar = true);
    final url = await StorageService()
        .uploadAvatar(File(picked.path), widget.userId);
    await FirestoreService().updateUser(widget.userId, {'avatarUrl': url});
    context.read<AuthProvider>().refreshUser();
    await _loadData();
    setState(() => _updatingAvatar = false);
  }

  Future<void> _toggleFollow() async {
    final me = context.read<AuthProvider>().user;
    if (me == null || _user == null) return;
    final db = FirestoreService();
    if (_user!.followers.contains(me.uid)) {
      await db.unfollowUser(me.uid, _user!.uid);
    } else {
      await db.followUser(me.uid, _user!.uid);
    }
    await _loadData();
    context.read<AuthProvider>().refreshUser();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.violet),
        ),
      );
    }

    final user = _user;
    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Center(child: Text('User not found',
            style: TextStyle(color: AppColors.textSecond))),
      );
    }

    final myUid = context.read<AuthProvider>().uid ?? '';
    final isFollowing = user.followers.contains(myUid);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            backgroundColor: AppColors.bgPrimary,
            expandedHeight: 0,
            pinned: true,
            leading: !_isMyProfile
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 18),
                    onPressed: () => context.pop(),
                  )
                : null,
            title: Text(
              _isMyProfile ? 'My Profile' : '@${user.username}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              if (_isMyProfile)
                PopupMenuButton(
                  icon: const Icon(Icons.more_vert_rounded,
                      color: AppColors.textSecond),
                  color: AppColors.card,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      child: const ListTile(
                        leading: Icon(Icons.edit_outlined,
                            color: AppColors.textSecond),
                        title: Text('Edit Profile',
                            style: TextStyle(color: AppColors.textPrimary)),
                        contentPadding: EdgeInsets.zero,
                      ),
                      onTap: () => _showEditProfile(user),
                    ),
                    PopupMenuItem(
                      child: const ListTile(
                        leading: Icon(Icons.logout_rounded,
                            color: AppColors.error),
                        title: Text('Sign Out',
                            style: TextStyle(color: AppColors.error)),
                        contentPadding: EdgeInsets.zero,
                      ),
                      onTap: () async {
                        await context.read<AuthProvider>().signOut();
                        if (context.mounted) context.go('/auth/login');
                      },
                    ),
                  ],
                ),
              if (!_isMyProfile)
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded,
                      color: AppColors.textSecond),
                  onPressed: () {},
                ),
            ],
          ),
        ],
        body: RefreshIndicator(
          onRefresh: _loadData,
          color: AppColors.violet,
          backgroundColor: AppColors.card,
          child: ListView(
            children: [
              // Header
              _ProfileHeader(
                user: user,
                isMyProfile: _isMyProfile,
                isFollowing: isFollowing,
                updatingAvatar: _updatingAvatar,
                onAvatarTap: _isMyProfile ? _updateAvatar : null,
                onFollowTap: _isMyProfile ? null : _toggleFollow,
                onMessageTap: _isMyProfile
                    ? null
                    : () async {
                        final me = context.read<AuthProvider>().user!;
                        final chatId = await context
                            .read<ChatProvider>()
                            .getOrCreateChat(
                              me.uid,
                              user.uid,
                              {
                                'displayName': me.displayName,
                                'avatarUrl': me.avatarUrl,
                              },
                              {
                                'displayName': user.displayName,
                                'avatarUrl': user.avatarUrl,
                              },
                            );
                        if (context.mounted) {
                          context.go(
                              '/home/chat/$chatId', extra: user.uid);
                        }
                      },
              ),

              // Stats
              _StatsRow(user: user),

              // Interests
              if (user.interests.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Wrap(
                    spacing: 6, runSpacing: 6,
                    children: user.interests
                        .map((i) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.violet.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: AppColors.violet.withOpacity(0.3),
                                    width: 0.5),
                              ),
                              child: Text(i,
                                  style: const TextStyle(
                                      color: AppColors.violetLight,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500)),
                            ))
                        .toList(),
                  ),
                ),

              // Tabs
              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.divider),
                  ),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.violet,
                  indicatorWeight: 2,
                  labelColor: AppColors.violet,
                  unselectedLabelColor: AppColors.textMuted,
                  tabs: const [
                    Tab(text: 'Posts'),
                    Tab(text: 'Events'),
                  ],
                ),
              ),

              // Posts grid / list
              SizedBox(
                height: 600,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _posts.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: Text('No posts yet',
                                  style: TextStyle(
                                      color: AppColors.textMuted)),
                            ),
                          )
                        : ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: _posts.length,
                            itemBuilder: (_, i) => PostCard(
                              post: _posts[i],
                              currentUid: myUid,
                            ),
                          ),
                    const Center(
                      child: Text('Events coming soon',
                          style: TextStyle(color: AppColors.textMuted)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditProfile(UserModel user) {
    final nameCtrl = TextEditingController(text: user.displayName);
    final bioCtrl = TextEditingController(text: user.bio);
    final locationCtrl = TextEditingController(text: user.location);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edit Profile',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 20),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(labelText: 'Display Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bioCtrl,
              maxLines: 3,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(labelText: 'Bio'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: locationCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(labelText: 'Location'),
            ),
            const SizedBox(height: 24),
            NexButton(
              label: 'Save Changes',
              onPressed: () async {
                await FirestoreService().updateUser(user.uid, {
                  'displayName': nameCtrl.text.trim(),
                  'bio': bioCtrl.text.trim(),
                  'location': locationCtrl.text.trim(),
                });
                context.read<AuthProvider>().refreshUser();
                _loadData();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              gradient: AppColors.violetGrad,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserModel user;
  final bool isMyProfile;
  final bool isFollowing;
  final bool updatingAvatar;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onFollowTap;
  final VoidCallback? onMessageTap;

  const _ProfileHeader({
    required this.user,
    required this.isMyProfile,
    required this.isFollowing,
    required this.updatingAvatar,
    this.onAvatarTap,
    this.onFollowTap,
    this.onMessageTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Avatar
              GestureDetector(
                onTap: onAvatarTap,
                child: Stack(
                  children: [
                    Container(
                      width: 86, height: 86,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: user.avatarUrl.isEmpty
                            ? AppColors.violetGrad
                            : null,
                        border: Border.all(
                            color: AppColors.violet, width: 2.5),
                      ),
                      child: ClipOval(
                        child: updatingAvatar
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.white))
                            : user.avatarUrl.isNotEmpty
                                ? Image.network(user.avatarUrl,
                                    fit: BoxFit.cover)
                                : Center(
                                    child: Text(
                                      user.displayName
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 32,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                      ),
                    ),
                    if (isMyProfile)
                      Positioned(
                        bottom: 2, right: 2,
                        child: Container(
                          width: 26, height: 26,
                          decoration: BoxDecoration(
                            color: AppColors.violet,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.bgPrimary, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Colors.white, size: 13),
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),

              // Action buttons
              if (!isMyProfile) ...[
                GestureDetector(
                  onTap: onMessageTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: const Text('Message',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onFollowTap,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: isFollowing ? null : AppColors.violetGrad,
                      color:
                          isFollowing ? AppColors.surface : null,
                      borderRadius: BorderRadius.circular(12),
                      border: isFollowing
                          ? Border.all(color: AppColors.divider)
                          : null,
                    ),
                    child: Text(
                      isFollowing ? 'Following' : 'Follow',
                      style: TextStyle(
                          color: isFollowing
                              ? AppColors.textPrimary
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    ),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Text(
                user.displayName,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700),
              ),
              if (user.isVerified) ...[
                const SizedBox(width: 6),
                const Icon(Icons.verified_rounded,
                    color: AppColors.violet, size: 18),
              ],
            ],
          ),

          Text(
            '@${user.username}',
            style: const TextStyle(
                color: AppColors.textMuted, fontSize: 14),
          ),

          if (user.bio.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(user.bio,
                style: const TextStyle(
                    color: AppColors.textSecond,
                    fontSize: 14,
                    height: 1.5)),
          ],

          if (user.location.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    color: AppColors.textMuted, size: 14),
                const SizedBox(width: 4),
                Text(user.location,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13)),
              ],
            ),
          ],
          const SizedBox(height: 16),
        ],
      ).animate().fadeIn(),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final UserModel user;
  const _StatsRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Row(
          children: [
            _StatItem(label: 'Posts', value: '${user.postCount}'),
            _Divider(),
            _StatItem(label: 'Followers', value: '${user.followerCount}'),
            _Divider(),
            _StatItem(label: 'Following', value: '${user.followingCount}'),
            _Divider(),
            _StatItem(label: 'Rep', value: '${user.reputationScore}'),
          ],
        ),
      ).animate().fadeIn(delay: 100.ms),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1, height: 32,
        color: AppColors.divider,
      );
}
