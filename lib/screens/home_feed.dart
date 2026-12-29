import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/feed_post.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import 'image_viewer_screen.dart';

class HomeFeed extends StatefulWidget {
  const HomeFeed({super.key});

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> {
  String _filter = 'Latest';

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
              child: _filter == 'Latest'
                  ? const _LatestFeed()
                  : _EmptyFilter(label: _filter),
            ),
          ],
        ),
      ),
    );
  }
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

class _EmptyFilter extends StatelessWidget {
  const _EmptyFilter({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$label is empty for now',
        style: GoogleFonts.manrope(
          color: AppColors.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _LatestFeed extends StatelessWidget {
  const _LatestFeed();

  @override
  Widget build(BuildContext context) {
    final post = SampleFeed.latest;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _PostCard(post: post),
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
                  builder: (_) => ImageViewerScreen(imageAsset: post.imageAsset),
                ),
              );
            },
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.line),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Image.asset(
                post.imageAsset,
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
