import 'package:app/repositories/api.dart';

class HealthApiRepository {
  Future<String> postHealthCheck() async {
    final response = await postApi('/api/health');
    if (response.statusCode != 201) {
      throw Exception('Failed to post health check');
    }
    return response.data;
  }
}
