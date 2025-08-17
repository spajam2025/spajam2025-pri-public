class RecruitRequest {
  final String title;
  final String description;
  final List<DateTime> dates;
  final double lat;
  final double long;

  RecruitRequest({
    required this.title,
    required this.description,
    required this.dates,
    required this.lat,
    required this.long,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'dates': dates.map((date) => date.toUtc().toIso8601String()).toList(),
      'lat': lat,
      'long': long,
    };
  }
}

class RecruitResponse {
  final String id;
  final String title;
  final String description;
  final List<DateTime> dates;
  final double lat;
  final double long;
  final String userId;
  final DateTime createdAt;

  RecruitResponse({
    required this.id,
    required this.title,
    required this.description,
    required this.dates,
    required this.lat,
    required this.long,
    required this.userId,
    required this.createdAt,
  });

  factory RecruitResponse.fromJson(Map<String, dynamic> json) {
    return RecruitResponse(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      dates: (json['dates'] as List)
          .map((date) => DateTime.parse(date as String))
          .toList(),
      lat: (json['lat'] as num).toDouble(),
      long: (json['long'] as num).toDouble(),
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class RecruitListResponse {
  final List<RecruitResponse> recruits;
  final int total;

  RecruitListResponse({
    required this.recruits,
    required this.total,
  });

  factory RecruitListResponse.fromJson(Map<String, dynamic> json) {
    return RecruitListResponse(
      recruits: (json['recruits'] as List)
          .map((item) => RecruitResponse.fromJson(item as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
    );
  }
}
