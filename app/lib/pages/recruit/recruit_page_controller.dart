import 'package:app/models/recruit_model.dart';
import 'package:app/repositories/api/recruit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final recruitControllerProvider =
    StateNotifierProvider<RecruitController, RecruitPageState>(
      (ref) => RecruitController(RecruitApiRepository()),
    );

class RecruitController extends StateNotifier<RecruitPageState> {
  RecruitController(this.repo) : super(const RecruitPageState());
  final RecruitApiRepository repo;

  Future<void> postRecruit(RecruitRequest input) async {
    try {
      state = state.copyWith(isLoading: true);
      await repo.postRecruit(input);

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: '投稿に失敗しました');
    }
  }

  Future<DateTime?> pickDateTime(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null) return null;

    if (!context.mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> loadRecruits() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);
      final response = await repo.getRecruits();
      state = state.copyWith(
        isLoading: false,
        recruits: response.recruits,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: '募集一覧の取得に失敗しました: $e',
      );
    }
  }

  Future<void> searchRecruits({
    String? keyword,
    double? lat,
    double? long,
    double? radius,
    String? startDate,
    String? endDate,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);
      final response = await repo.searchRecruits(
        keyword: keyword,
        lat: lat,
        long: long,
        radius: radius,
        startDate: startDate,
        endDate: endDate,
      );
      state = state.copyWith(
        isLoading: false,
        recruits: response.recruits,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: '募集検索に失敗しました: $e',
      );
    }
  }
}

class RecruitPageState {
  const RecruitPageState({
    this.isLoading = false,
    this.errorMessage,
    this.recruits = const [],
  });
  final bool isLoading;
  final String? errorMessage;
  final List<RecruitResponse> recruits;

  RecruitPageState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<RecruitResponse>? recruits,
  }) {
    return RecruitPageState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      recruits: recruits ?? this.recruits,
    );
  }
}
