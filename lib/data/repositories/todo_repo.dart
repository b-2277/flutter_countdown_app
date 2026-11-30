import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

// 回调类型升级：直接传递 TodoItem 对象，让 TimerScreen 拿到所有信息（颜色、图标、时间）
typedef TodoStartCallback = void Function(String todoId, String title, int minutes, IconData icon, Color color);

class TodoItem {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final int targetMinutes;

  TodoItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.targetMinutes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'iconCodePoint': icon.codePoint,
    'iconFontFamily': icon.fontFamily,
    'colorValue': color.toARGB32(),
    'targetMinutes': targetMinutes,
  };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
    id: json['id'],
    title: json['title'],
    icon: IconData(json['iconCodePoint'], fontFamily: json['iconFontFamily']),
    color: Color(json['colorValue']),
    targetMinutes: json['targetMinutes'] ?? 25,
  );
}

class TodoRepo extends ChangeNotifier {
  List<TodoItem> _todos = [];
  final _uuid = const Uuid();
  static const String _storageKey = 'todo_list_data';

  TodoStartCallback? onStartTask;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_storageKey);
    if (jsonString != null) {
      final List<dynamic> decodedList = jsonDecode(jsonString);
      _todos = decodedList.map((e) => TodoItem.fromJson(e)).toList();
    }
    notifyListeners();
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = jsonEncode(_todos.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, jsonString);
  }

  List<TodoItem> getAll() => List.unmodifiable(_todos);

  void add(TodoItem item) {
    _todos.insert(0, item);
    _saveToStorage();
    notifyListeners();
  }

  void remove(String id) {
    _todos.removeWhere((e) => e.id == id);
    _saveToStorage();
    notifyListeners();
  }
}