import 'package:cloud_firestore/cloud_firestore.dart';

class FeedPost {
  const FeedPost({
    required this.id,
    required this.authorHandle,
    required this.authorName,
    required this.publishedAt,
    required this.imageUrl,
    required this.contentTitle,
    required this.filter,
  });

  final String id;
  final String authorHandle;
  final String authorName;
  final DateTime publishedAt;
  final String imageUrl;
  final String contentTitle;
  final String filter;

  String get authorInitial {
    final source = authorName.trim().isNotEmpty ? authorName : authorHandle;
    return source.replaceAll('@', '').substring(0, 1).toUpperCase();
  }

  factory FeedPost.fromFirestore(String id, Map<String, dynamic> data) {
    return FeedPost(
      id: id,
      authorHandle: _readString(data['authorHandle'], '@systemuser'),
      authorName: _readString(data['authorName'], 'System User'),
      publishedAt: _readDate(data['publishedAt']),
      imageUrl: _readString(data['imageUrl'], ''),
      contentTitle: _readString(data['contentTitle'], ''),
      filter: _readString(data['filter'], 'latest'),
    );
  }
}

String _readString(Object? value, String fallback) {
  if (value is String && value.trim().isNotEmpty) {
    return value.trim();
  }
  return fallback;
}

DateTime _readDate(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}
