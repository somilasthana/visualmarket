import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/feed_post.dart';

class PostsRepository {
  PostsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Query<Map<String, dynamic>> get _postsQuery =>
      _firestore.collection('posts').orderBy('publishedAt', descending: true);

  Stream<List<FeedPost>> watchPosts() {
    return _postsQuery.snapshots().map(_postsFromSnapshot);
  }

  Future<List<FeedPost>> fetchPosts() async {
    final snapshot = await _postsQuery.get(
      const GetOptions(source: Source.server),
    );
    return _postsFromSnapshot(snapshot);
  }

  List<FeedPost> _postsFromSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map((doc) => FeedPost.fromFirestore(doc.id, doc.data()))
        .toList();
  }
}
