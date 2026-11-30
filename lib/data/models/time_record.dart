import 'activity_type.dart';

class TimeRecord {
  final String id;
  final ActivityType activityType;
  final DateTime startTime;
  final int totalSeconds;

  TimeRecord({
    required this.id,
    required this.activityType,
    required this.startTime,
    required this.totalSeconds,
  });

  // 转成 JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'activityType': activityType.toJson(),
    'startTime': startTime.toIso8601String(),
    'totalSeconds': totalSeconds,
  };

  // 从 JSON 还原
  factory TimeRecord.fromJson(Map<String, dynamic> json) => TimeRecord(
    id: json['id'],
    activityType: ActivityType.fromJson(json['activityType']),
    startTime: DateTime.parse(json['startTime']),
    totalSeconds: json['totalSeconds'],
  );
}