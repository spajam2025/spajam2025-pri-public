import 'package:app/models/category_name.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Score {
  final CategoryName categoryName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String id;
  final String userId;
  final double value;
  final Details details;

  Score({
    required this.categoryName,
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.userId,
    required this.value,
    required this.details,
  });

  factory Score.fromJson(Map<String, dynamic> json) {
    return Score(
      categoryName: CategoryName.fromString(json['category_name']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
      id: json['id'],
      userId: json['user_id'],
      value: (json['value'] as num).toDouble(),
      details: Details.fromJson(json['details']),
    );
  }
  static DateTime _toDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    } else if (value is String) {
      return DateTime.parse(value);
    } else {
      throw ArgumentError(
        'Expected Timestamp or String, but got ${value.runtimeType}',
      );
    }
  }
}

class Details {
  final double currentRecordPeriod;
  final bool isGroupTraining;
  final bool isRecordBroken;
  final bool isTrainingDone;
  final double m;
  final double previousRecordPeriod;

  Details({
    required this.currentRecordPeriod,
    required this.isGroupTraining,
    required this.isRecordBroken,
    required this.isTrainingDone,
    required this.m,
    required this.previousRecordPeriod,
  });

  factory Details.fromJson(Map<String, dynamic> json) {
    return Details(
      currentRecordPeriod: (json['current_record_period'] as num).toDouble(),
      isGroupTraining: json['is_group_training'],
      isRecordBroken: json['is_record_broken'],
      isTrainingDone: json['is_training_done'],
      m: (json['m'] as num).toDouble(),
      previousRecordPeriod: (json['previous_record_period'] as num).toDouble(),
    );
  }
}
