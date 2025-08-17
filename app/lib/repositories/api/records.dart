import 'package:app/models/user_training_record.dart';
import 'package:app/repositories/api.dart';

class CreateRecordRequest {
  final String categoryName;
  final String trainingContent;
  final int weight;
  final bool isJointTraining;
  final DateTime trainedAt;
  final List<String> imagesBase64;

  CreateRecordRequest({
    required this.categoryName,
    required this.trainingContent,
    required this.weight,
    required this.isJointTraining,
    required this.trainedAt,
    this.imagesBase64 = const [],
  });

  Map<String, dynamic> toJson() {
    final utc = trainedAt.toUtc();
    final trainedAtString = '${utc.toIso8601String().split('.').first}Z';
    return {
      'category_name': categoryName,
      'training_content': trainingContent,
      'weight': weight,
      'is_joint_training': isJointTraining,
      'trained_at': trainedAtString,
      'images_base64': imagesBase64,
    };
  }
}

class RecordsRepository {
  final String userId;

  RecordsRepository({required this.userId});

  Future<UserTrainingRecord> create(CreateRecordRequest request) async {
    final response = await postApi('/api/records', data: request.toJson());
    if (response.statusCode != 201) {
      throw Exception('Failed to create record');
    }
    return UserTrainingRecord.fromJson(response.data);
  }
}
