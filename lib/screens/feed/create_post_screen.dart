import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/custom_button.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _contentCtrl = TextEditingController();
  String _category = 'General';
  List<File> _images = [];
  bool _isAnonymous = false;
  List<String> _tags = [];
  bool _posting = false;

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) {
      setState(() {
        _images = picked.take(4).map((x) => File(x.path)).toList();
      });
    }
  }

  Future<void> _post() async {
    if (_contentCtrl.text.trim().isEmpty && _images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write something or add an image')),
      );
      return;
    }
    setState(() => _posting = true);
    final user = context.read<AuthProvider>().user!;
    final ok = await context.read<PostProvider>().createPost(
      author: user,
      content: _contentCtrl.text.trim(),
      category: _category,
      tags: _tags,
      images: _images,
      isAnonymous: _isAnonymous,
    );
    if (ok && mounted) {
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post shared! 🎉')),
      );
    }
    if (mounted) setState(() => _posting = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('Create Post'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: NexButton(
              label: 'Share',
              onPressed: _post,
              loading: _posting,
              gradient: AppColors.violetGrad,
              small: true,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author row
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.violet,
                  backgroundImage: (user?.avatarUrl.isNotEmpty == true && !_isAnonymous)
                      ? NetworkImage(user!.avatarUrl)
                      : null,
                  child: (user?.avatarUrl.isEmpty != false || _isAnonymous)
                      ? Text(
                          _isAnonymous
                              ? '?'
                              : (user?.displayName.isNotEmpty == true
                                  ? user!.displayName[0].toUpperCase()
                                  : 'U'),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isAnonymous ? 'Anonymous' : (user?.displayName ?? ''),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                    ),
                    // Category chip
                    GestureDetector(
                      onTap: _showCategoryPicker,
                      child: Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.violet.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.violet.withOpacity(0.4),
                              width: 0.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _category,
                              style: const TextStyle(
                                  color: AppColors.violetLight,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.keyboard_arrow_down_rounded,
                                color: AppColors.violetLight, size: 14),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Anonymous toggle
                Row(
                  children: [
                    const Text('Anon',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(width: 6),
                    Switch(
                      value: _isAnonymous,
                      onChanged: (v) => setState(() => _isAnonymous = v),
                      activeColor: AppColors.violet,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Text field
            TextField(
              controller: _contentCtrl,
              maxLines: null,
              minLines: 5,
              autofocus: true,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  height: 1.6),
              decoration: const InputDecoration(
                hintText: "What's on your mind? Share with your community...",
                hintStyle: TextStyle(
                    color: AppColors.textHint,
                    fontSize: 16,
                    height: 1.6),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
            ),

            // Image previews
            if (_images.isNotEmpty) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _images[i],
                          width: 180, height: 200,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 6, right: 6,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _images.removeAt(i)),
                          child: Container(
                            width: 26, height: 26,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                color: Colors.white, size: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),
            const Divider(color: AppColors.divider),
            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                _ActionBtn(
                  icon: Icons.image_outlined,
                  label: 'Photo',
                  onTap: _pickImages,
                ),
                const SizedBox(width: 8),
                _ActionBtn(
                  icon: Icons.tag_rounded,
                  label: 'Tags',
                  onTap: _showTagPicker,
                ),
                const SizedBox(width: 8),
                _ActionBtn(
                  icon: Icons.location_on_outlined,
                  label: 'Location',
                  onTap: () {},
                ),
              ],
            ),

            if (_tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: _tags
                    .map((t) => Chip(
                          label: Text('#$t',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.violetLight)),
                          deleteIcon: const Icon(Icons.close, size: 14,
                              color: AppColors.textMuted),
                          onDeleted: () =>
                              setState(() => _tags.remove(t)),
                          backgroundColor:
                              AppColors.violet.withOpacity(0.1),
                          side: BorderSide(
                              color: AppColors.violet.withOpacity(0.3),
                              width: 0.5),
                          padding: EdgeInsets.zero,
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Category',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: AppConstants.postCategories
                  .map((cat) => ChoiceChip(
                        label: Text(cat),
                        selected: _category == cat,
                        onSelected: (_) {
                          setState(() => _category = cat);
                          Navigator.pop(context);
                        },
                        selectedColor:
                            AppColors.violet.withOpacity(0.3),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showTagPicker() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add Tags',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              autofocus: true,
              style:
                  const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                  hintText: 'Enter tag and press Enter'),
              onSubmitted: (val) {
                if (val.trim().isNotEmpty &&
                    !_tags.contains(val.trim())) {
                  setState(() => _tags.add(val.trim()));
                  ctrl.clear();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textMuted, size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecond,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
