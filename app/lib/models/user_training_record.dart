import 'package:app/models/category_name.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserTrainingRecord {
  final String id;
  final CategoryName categoryName;
  final DateTime createdAt;
  final DateTime trainedAt;
  final bool isJointTraining;
  final double weight;
  final String trainingContent;
  final List<String> imageUrls;

  const UserTrainingRecord({
    required this.id,
    required this.categoryName,
    required this.createdAt,
    required this.trainedAt,
    required this.isJointTraining,
    required this.weight,
    required this.trainingContent,
    this.imageUrls = const [],
  });

  factory UserTrainingRecord.fromJson(Map<String, dynamic> json) {
    final DateTime created = _toDateTime(json['created_at']);
    final DateTime trained = _toDateTime(json['trained_at']);
    final dynamic weightRaw = json['weight'] ?? 0;
    final double weight = (weightRaw is num) ? weightRaw.toDouble() : 0;

    return UserTrainingRecord(
      id: json['id'],
      categoryName: CategoryName.fromString(json['category_name']),
      createdAt: created,
      trainedAt: trained,
      isJointTraining: (json['is_joint_training'] ?? false) as bool,
      weight: weight,
      imageUrls: (json['image_urls'] as List<dynamic>?)?.cast<String>() ?? [],
      trainingContent: json['training_content'],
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
