// lib/core/app_global.dart
import 'package:countdown_timer/data/repositories/activity_type_repo.dart';
import 'package:countdown_timer/data/repositories/goal_repo.dart';
import 'package:countdown_timer/data/repositories/time_record_repo.dart';

/// 目标模型（goal_repo 依赖它）。
class Goal {
  final String id;
  final String title;
  final int targetMinutes;

  Goal({
    required this.id,
    required this.title,
    required this.targetMinutes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'targetMinutes': targetMinutes,
      };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
        id: json['id'],
        title: json['title'],
        targetMinutes: json['targetMinutes'] ?? 0,
      );
}

class AppGlobal {
  static final AppGlobal _instance = AppGlobal._internal();
  factory AppGlobal() => _instance;
  AppGlobal._internal();

  final ActivityTypeRepo activityTypeRepo = ActivityTypeRepo();
  final TimeRecordRepo timeRecordRepo = TimeRecordRepo();
  final GoalRepo goalRepo = GoalRepo();
}
