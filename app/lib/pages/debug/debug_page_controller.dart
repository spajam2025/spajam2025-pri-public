import 'package:app/repositories/api/health.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final debugPageControllerProvider = Provider<DebugPageController>((ref) {
  return DebugPageController();
});

class DebugPageController {
  final HealthApiRepository _healthApiRepository = HealthApiRepository();

  Future<String> checkHealth() async {
    return await _healthApiRepository.postHealthCheck();
  }
}
