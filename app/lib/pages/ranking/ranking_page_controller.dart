import 'package:app/models/latest_score.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final latestScoresProvider = StreamProvider<List<LatestScore>>((ref) {
  final col = FirebaseFirestore.instance
      .collection('latest_scores')
      .withConverter<LatestScore>(
        fromFirestore: (snap, _) => LatestScore.fromFirestore(snap),
        toFirestore: (obj, _) => obj.toJson(),
      );
  return col
      .orderBy('gira_score', descending: true)
      .snapshots()
      .map((qs) => qs.docs.map((d) => d.data()).toList());
});
