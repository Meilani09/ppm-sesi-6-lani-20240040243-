import 'package:flutter/material.dart';

import '../models/post.dart';
import '../services/post_service.dart';
import '../theme/app_theme.dart';
import '../utils/text_utils.dart';
import '../widgets/error_view.dart';
import '../widgets/gradient_app_bar.dart';
import 'add_post_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.service});

  /// Bisa diganti saat pengujian (mock client).
  final PostService? service;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PostService _service;
  late Future<List<Post>> _postsFuture;

  /// Pengumuman yang baru dibuat (JSONPlaceholder tidak menyimpan data).
  final List<Post> _localPosts = [];

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? PostService();
    // Future dipanggil di initState, BUKAN di build().
    _postsFuture = _service.fetchPosts();
  }

  void _reload() {
    setState(() => _postsFuture = _service.fetchPosts());
  }

  Future<void> _onRefresh() async {
    final future = _service.fetchPosts();
    setState(() => _postsFuture = future);
    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder; indikator refresh cukup selesai.
    }
  }

  Future<void> _openAddPost() async {
    final created = await Navigator.of(context).push<Post>(
      MaterialPageRoute<Post>(
        builder: (_) => AddPostScreen(service: _service),
      ),
    );

    if (created == null || !mounted) return;

    setState(() => _localPosts.insert(0, created));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Pengumuman berhasil dibuat (ID ${created.id}).',
                ),
              ),
            ],
          ),
        ),
      );
  }

  void _openDetail(Post post) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(post: post, service: _service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'NusaInfo',
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPost,
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('Buat Pengumuman'),
      ),
      body: FutureBuilder<List<Post>>(
        future: _postsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingView();
          }

          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error!, onRetry: _reload);
          }

          final posts = [..._localPosts, ...?snapshot.data];

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: posts.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _Header(count: posts.length);
                }
                final post = posts[index - 1];
                return _PostCard(
                  post: post,
                  index: index - 1,
                  isNew: index - 1 < _localPosts.length,
                  onTap: () => _openDetail(post),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(strokeWidth: 5),
          const SizedBox(height: 16),
          Text(
            'Memuat pengumuman...',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengumuman Terbaru',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tarik ke bawah untuk memuat ulang',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.secondary.withAlpha(34),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count item',
              style: TextStyle(
                color: scheme.secondary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.post,
    required this.index,
    required this.isNew,
    required this.onTap,
  });

  final Post post;
  final int index;
  final bool isNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final color = userColor(post.userId);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + (index % 6) * 70),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: child,
        ),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: color, width: 6)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    child: Text(
                      '${post.userId}',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isNew)
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.tertiary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'BARU',
                              style: TextStyle(
                                color: scheme.onTertiary,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        Text(
                          capitalize(post.title),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          capitalize(post.body.replaceAll('\n', ' ')),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurface.withAlpha(170),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
