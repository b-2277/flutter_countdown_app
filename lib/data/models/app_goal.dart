// lib/core/app_global.dart
import 'package:countdown_timer/data/repositories/activity_type_repo.dart';
import 'package:countdown_timer/data/repositories/goal_repo.dart';
import 'package:countdown_timer/data/repositories/time_record_repo.dart';

class AppGlobal {
  static final AppGlobal _instance = AppGlobal._internal();
  factory AppGlobal() => _instance;
  AppGlobal._internal();

  final ActivityTypeRepo activityTypeRepo = ActivityTypeRepo();
  final TimeRecordRepo timeRecordRepo = TimeRecordRepo();
  final GoalRepo goalRepo = GoalRepo();
}