import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/feed_post.dart';

class PostsRepository {
  PostsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<FeedPost>> watchPosts() {
    return _firestore
        .collection('posts')
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FeedPost.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }
}
