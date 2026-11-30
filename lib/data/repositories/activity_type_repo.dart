import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/activity_type.dart';

class ActivityTypeRepo extends ChangeNotifier {
  List<ActivityType> _types = [];
  final _uuid = const Uuid();
  static const String _storageKey = 'activity_types_data';

  // 初始化时读取数据
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_storageKey);

    if (jsonString != null) {
      final List<dynamic> decodedList = jsonDecode(jsonString);
      _types = decodedList.map((e) => ActivityType.fromJson(e)).toList();
    } else {
      // 如果第一次打开，给点默认数据
      _types = [
        ActivityType(id: _uuid.v4(), name: "走路", icon: Icons.directions_walk, color: Colors.green, targetMinutes: 30),
        ActivityType(id: _uuid.v4(), name: "上厕所", icon: Icons.access_time_filled, color: Colors.red, targetMinutes: 5),
        ActivityType(id: _uuid.v4(), name: "写作业", icon: Icons.edit, color: Colors.purple, targetMinutes: 45),
      ];
      _saveToStorage();
    }
    notifyListeners();
  }

  // 保存到本地
  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = jsonEncode(_types.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, jsonString);
  }

  List<ActivityType> getAll() => List.unmodifiable(_types);

  void add(ActivityType type) {
    _types.add(type);
    _saveToStorage(); // 每次新增保存
    notifyListeners();
  }

  void update(ActivityType updatedType) {
    final index = _types.indexWhere((e) => e.id == updatedType.id);
    if (index != -1) {
      _types[index] = updatedType;
      _saveToStorage(); // 每次更新保存
      notifyListeners();
    }
  }

  void remove(String id) {
    _types.removeWhere((e) => e.id == id);
    _saveToStorage(); // 每次删除保存
    notifyListeners();
  }
}