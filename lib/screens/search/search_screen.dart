import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  List<UserModel> _results = [];
  bool _loading = false;
  String _lastQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim() == _lastQuery) return;
    _lastQuery = query.trim();
    if (query.trim().isEmpty) {
      setState(() { _results = []; _loading = false; });
      return;
    }
    setState(() => _loading = true);
    final results = await FirestoreService().searchUsers(query.trim());
    if (mounted) setState(() { _results = results; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
          decoration: const InputDecoration(
            hintText: 'Search people, topics...',
            hintStyle: TextStyle(color: AppColors.textHint),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
          onChanged: (q) => _search(q),
        ),
        actions: [
          if (_searchCtrl.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
              onPressed: () {
                _searchCtrl.clear();
                _search('');
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.violet))
          : _results.isEmpty && _lastQuery.isNotEmpty
              ? _NoResults(query: _lastQuery)
              : _lastQuery.isEmpty
                  ? _SearchSuggestions()
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (_, i) {
                        final user = _results[i];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 6),
                          leading: CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.violet,
                            backgroundImage: user.avatarUrl.isNotEmpty
                                ? NetworkImage(user.avatarUrl)
                                : null,
                            child: user.avatarUrl.isEmpty
                                ? Text(
                                    user.displayName.substring(0, 1).toUpperCase(),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700),
                                  )
                                : null,
                          ),
                          title: Row(
                            children: [
                              Text(user.displayName,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600)),
                              if (user.isVerified) ...[
                                const SizedBox(width: 4),
                                const Icon(Icons.verified_rounded,
                                    color: AppColors.violet, size: 14),
                              ],
                            ],
                          ),
                          subtitle: Text('@${user.username}',
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 13)),
                          trailing: Text(
                            '${user.followerCount} followers',
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12),
                          ),
                          onTap: () =>
                              context.go('/home/profile/${user.uid}'),
                        ).animate().fadeIn(
                            delay: Duration(milliseconds: i * 50));
                      },
                    ),
    );
  }
}

class _NoResults extends StatelessWidget {
  final String query;
  const _NoResults({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded,
              color: AppColors.textMuted, size: 56),
          const SizedBox(height: 16),
          Text('No results for "$query"',
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Try a different name or username',
              style: TextStyle(color: AppColors.textMuted)),
        ],
      ).animate().fadeIn(),
    );
  }
}

class _SearchSuggestions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final topics = [
      ('🎮', 'Gaming'), ('🎵', 'Music'), ('🍕', 'Food'),
      ('📸', 'Photography'), ('💻', 'Technology'), ('🏃', 'Fitness'),
      ('🎨', 'Art'), ('📚', 'Books'), ('🌿', 'Nature'), ('✈️', 'Travel'),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Trending Topics',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10, runSpacing: 10,
            children: topics
                .map((t) => GestureDetector(
                      onTap: () {},
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.divider, width: 0.5),
                        ),
                        child: Text(
                          '${t.$1} ${t.$2}',
                          style: const TextStyle(
                              color: AppColors.textSecond,
                              fontSize: 13,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ).animate().fadeIn(
                        delay: Duration(
                            milliseconds: topics.indexOf(t) * 40)))
                .toList(),
          ),
        ],
      ),
    );
  }
}
