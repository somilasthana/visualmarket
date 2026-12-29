class FeedPost {
  const FeedPost({
    required this.id,
    required this.authorHandle,
    required this.authorName,
    required this.publishedAt,
    required this.imageAsset,
    required this.contentTitle,
  });

  final String id;
  final String authorHandle;
  final String authorName;
  final DateTime publishedAt;
  final String imageAsset;
  final String contentTitle;

  String get authorInitial {
    final source = authorName.trim().isNotEmpty ? authorName : authorHandle;
    return source.replaceAll('@', '').substring(0, 1).toUpperCase();
  }
}

class SampleFeed {
  static final latest = FeedPost(
    id: 'sample-infosys-ownership',
    authorHandle: '@systemuser',
    authorName: 'System User',
    publishedAt: DateTime(2026, 12, 29),
    imageAsset: 'assets/images/content_example.jpg',
    contentTitle: 'Inside Infosys: How Shareholder Wealth Shifted Across Ownership Bands',
  );
}
