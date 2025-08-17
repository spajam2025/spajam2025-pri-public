import 'package:cloud_firestore/cloud_firestore.dart';

class LatestScore {
  final String userId;
  final int giraScore;

  LatestScore({required this.userId, required this.giraScore});

  factory LatestScore.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return LatestScore(
      userId: data['user_id'] as String? ?? doc.id,
      giraScore: (data['gira_score'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {'user_id': userId, 'gira_score': giraScore};
}
