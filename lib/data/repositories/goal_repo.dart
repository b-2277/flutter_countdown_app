import 'package:countdown_timer/data/models/app_goal.dart';

class GoalRepo {
  final List<Goal> _goals = [];

  List<Goal> getAll() => List.unmodifiable(_goals);
  void add(Goal g) => _goals.add(g);
}