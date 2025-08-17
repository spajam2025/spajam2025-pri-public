import 'package:app/models/recruit_model.dart';
import 'package:app/repositories/api.dart';

class RecruitApiRepository {
  Future<void> postRecruit(RecruitRequest body) async {
    final response = await postApi('/api/recruit', data: body.toJson());

    if (response.statusCode != 201) {
      throw Exception('Failed to post recruit: ${response.statusCode}');
    }
  }

  Future<RecruitListResponse> getRecruits({int limit = 20}) async {
    final response = await getApi(
      '/api/recruits',
      queryParameters: {'limit': limit.toString()},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to get recruits: ${response.statusCode}');
    }

    return RecruitListResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<RecruitListResponse> searchRecruits({
    String? keyword,
    double? lat,
    double? long,
    double? radius,
    String? startDate,
    String? endDate,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{'limit': limit.toString()};

    if (keyword != null && keyword.isNotEmpty) {
      queryParams['keyword'] = keyword;
    }
    if (lat != null) queryParams['lat'] = lat.toString();
    if (long != null) queryParams['long'] = long.toString();
    if (radius != null) queryParams['radius'] = radius.toString();
    if (startDate != null) queryParams['start_date'] = startDate;
    if (endDate != null) queryParams['end_date'] = endDate;

    final response = await getApi(
      '/api/recruits/search',
      queryParameters: queryParams,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to search recruits: ${response.statusCode}');
    }

    final res = RecruitListResponse.fromJson(
      response.data as Map<String, dynamic>,
    );

    if (res.recruits.isEmpty) {
      return RecruitListResponse(recruits: [], total: 0);
    }

    return res;
  }
}
