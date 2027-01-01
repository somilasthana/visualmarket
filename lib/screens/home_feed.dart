import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/feed_post.dart';
import '../services/posts_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/post_image.dart';
import 'image_viewer_screen.dart';

class HomeFeed extends StatefulWidget {
  const HomeFeed({super.key, this.repository});

  final PostsRepository? repository;

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> {
  String _filter = 'Latest';
  late final PostsRepository _repository =
      widget.repository ?? PostsRepository();
  StreamSubscription<List<FeedPost>>? _postsSub;
  List<FeedPost>? _posts;
  Object? _error;

  static const _filterValues = {
    'Latest': 'latest',
    'Popular': 'popular',
    "Editor's Pick": 'editors_pick',
  };

  @override
  void initState() {
    super.initState();
    _listenForPosts();
  }

  @override
  void dispose() {
    _postsSub?.cancel();
    super.dispose();
  }

  void _listenForPosts() {
    _postsSub?.cancel();
    _postsSub = _repository.watchPosts().listen(
      (posts) {
        if (!mounted) {
          return;
        }
        setState(() {
          _posts = posts;
          _error = null;
        });
      },
      onError: (Object error) {
        if (!mounted) {
          return;
        }
        setState(() => _error = error);
      },
    );
  }

  Future<void> _refresh() async {
    try {
      final posts = await _repository.fetchPosts();
      if (!mounted) {
        return;
      }
      setState(() {
        _posts = posts;
        _error = null;
      });
      _listenForPosts();
    } catch (error) {
      if (!mounted) {
        return;
      }
      if (_posts == null) {
        setState(() => _error = error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.cream,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Center(child: BrandMark(size: 32)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const BrandMark(size: 34, showWordmark: false),
                    const SizedBox(width: 14),
                    _FilterLink(
                      label: 'Latest',
                      selected: _filter == 'Latest',
                      onTap: () => setState(() => _filter = 'Latest'),
                    ),
                    const SizedBox(width: 18),
                    _FilterLink(
                      label: 'Popular',
                      selected: _filter == 'Popular',
                      onTap: () => setState(() => _filter = 'Popular'),
                    ),
                    const SizedBox(width: 18),
                    _FilterLink(
                      label: "Editor's Pick",
                      selected: _filter == "Editor's Pick",
                      onTap: () => setState(() => _filter = "Editor's Pick"),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.line),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.navy,
                backgroundColor: Colors.white,
                onRefresh: _refresh,
                child: _buildFeedBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedBody() {
    if (_error != null && _posts == null) {
      return _RefreshableMessage(message: _errorMessage(_error));
    }
    if (_posts == null) {
      return const _RefreshableMessage(child: CircularProgressIndicator());
    }

    final filterValue = _filterValues[_filter] ?? 'latest';
    final posts = _posts!.where((post) => post.filter == filterValue).toList();
    if (posts.isEmpty) {
      return _RefreshableMessage(message: '$_filter is empty for now');
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: posts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 28),
      itemBuilder: (context, index) => _PostCard(post: posts[index]),
    );
  }
}

String _errorMessage(Object? error) {
  final text = error.toString();
  if (text.contains('permission-denied') ||
      text.contains('PERMISSION_DENIED')) {
    return 'Firestore is blocking post reads. Allow public read on posts.';
  }
  return 'Could not load posts from Firebase.';
}

class _FilterLink extends StatelessWidget {
  const _FilterLink({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? AppColors.navy : AppColors.muted,
        ),
      ),
    );
  }
}

class _RefreshableMessage extends StatelessWidget {
  const _RefreshableMessage({this.message, this.child});

  final String? message;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.5,
          child: Center(
            child:
                child ??
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    message ?? '',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
          ),
        ),
      ],
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});

  final FeedPost post;

  @override
  Widget build(BuildContext context) {
    final dateLabel = _formatDate(post.publishedAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.navy,
              child: Text(
                post.authorInitial,
                style: GoogleFonts.manrope(
                  color: AppColors.goldSoft,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${post.authorHandle}  •  $dateLabel',
              style: GoogleFonts.manrope(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Material(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ImageViewerScreen(imageUrl: post.imageUrl),
                ),
              );
            },
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.line),
                borderRadius: BorderRadius.circular(16),
              ),
              child: PostImage(
                imageUrl: post.imageUrl,
                width: double.infinity,
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        InkWell(
          onTap: () {},
          child: Text(
            post.contentTitle,
            style: GoogleFonts.manrope(
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
