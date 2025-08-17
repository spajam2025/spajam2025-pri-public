import 'package:app/models/score.dart';
import 'package:app/models/user_training_record.dart';
import 'package:app/notifiers/auth_notifier.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final homePageProvider = StateNotifierProvider<HomePageNotifier, HomePageState>(
  (ref) => HomePageNotifier(ref: ref),
);

class HomePageNotifier extends StateNotifier<HomePageState> {
  final Ref ref;
  HomePageNotifier({required this.ref}) : super(HomePageState.initial()) {
    initState();
  }

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> initState() async {
    final uid = ref.read(authNotifierProvider).user?.uid;
    if (uid == null) {
      return;
    }
    subscribeUserTrainingRecords(uid);
    subscribeScores(uid);
  }

  // ================================
  // User Training Records
  // ================================
  void subscribeUserTrainingRecords(String uid) {
    final userTrainingRecords = firestore
        .collection('user_training_records')
        .doc(uid)
        .collection('records')
        .snapshots()
        .map(
          (event) => event.docs.map((doc) {
            try {
              return UserTrainingRecord.fromJson(doc.data());
            } catch (err) {
              debugPrint(err.toString());
            }
          }).toList(),
        );
    userTrainingRecords.listen((userTrainingRecords) {
      _onUserTrainingRecordsChanged(userTrainingRecords);
    });
  }

  void _onUserTrainingRecordsChanged(
    List<UserTrainingRecord?> userTrainingRecords,
  ) {
    final data =
        userTrainingRecords
            .where((record) => record != null)
            .map((record) => record!)
            .toList()
          ..sort((a, b) => b.trainedAt.compareTo(a.trainedAt));
    state = state.copyWith(userTrainingRecords: data);
    _createHeatmapData(data);
    _createGraphData(data);
  }

  void _createHeatmapData(List<UserTrainingRecord> userTrainingRecords) {
    final heatmapData = <DateTime, double>{};
    for (var record in userTrainingRecords) {
      final date = DateTime(
        record.trainedAt.year,
        record.trainedAt.month,
        record.trainedAt.day,
      );
      heatmapData[date] = (heatmapData[date] ?? 0) + 1;
    }
    state = state.copyWith(heatmapData: heatmapData);
  }

  void _createGraphData(List<UserTrainingRecord> userTrainingRecords) {
    final graphData = <DateTime, double>{};
    for (var record in userTrainingRecords) {
      graphData[record.trainedAt] = record.weight;
    }
    state = state.copyWith(graphData: graphData);
  }

  // ================================
  // Scores
  // ================================
  void subscribeScores(String uid) {
    final scores = firestore
        .collection('scores')
        .doc(uid)
        .collection('category_names')
        .doc('benchPress') // TODO: ここは一旦固定
        .collection('scores')
        .snapshots()
        .map(
          (event) => event.docs.map((doc) {
            try {
              return Score.fromJson(doc.data());
            } catch (err) {
              debugPrint(err.toString());
            }
          }).toList(),
        );
    scores.listen((scores) {
      _onScoresChanged(scores);
    });
  }

  void _onScoresChanged(List<Score?> scores) {
    final data = scores
        .where((score) => score != null)
        .map((score) => score!)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    state = state.copyWith(
      scores: data,
      latestScore: data.first.value.toDouble(),
    );
    _createScoreGraphData(data);
  }

  void _createScoreGraphData(List<Score> scores) {
    final graphData = <DateTime, double>{};
    for (var score in scores) {
      graphData[score.createdAt] = score.value;
    }
    state = state.copyWith(scoreGraphData: graphData);
  }
}

class HomePageState {
  final List<UserTrainingRecord> userTrainingRecords;
  final Map<DateTime, double> heatmapData;
  final Map<DateTime, double> graphData;
  final List<Score> scores;
  final Map<DateTime, double> scoreGraphData;
  final double latestScore;
  const HomePageState({
    required this.userTrainingRecords,
    required this.heatmapData,
    required this.graphData,
    required this.scores,
    required this.scoreGraphData,
    required this.latestScore,
  });

  factory HomePageState.initial() {
    return const HomePageState(
      userTrainingRecords: [],
      heatmapData: {},
      graphData: {},
      scores: [],
      scoreGraphData: {},
      latestScore: 0,
    );
  }

  HomePageState copyWith({
    List<UserTrainingRecord>? userTrainingRecords,
    Map<DateTime, double>? heatmapData,
    Map<DateTime, double>? graphData,
    List<Score>? scores,
    Map<DateTime, double>? scoreGraphData,
    double? latestScore,
  }) {
    return HomePageState(
      userTrainingRecords: userTrainingRecords ?? this.userTrainingRecords,
      heatmapData: heatmapData ?? this.heatmapData,
      graphData: graphData ?? this.graphData,
      scores: scores ?? this.scores,
      scoreGraphData: scoreGraphData ?? this.scoreGraphData,
      latestScore: latestScore ?? this.latestScore,
    );
  }
}
