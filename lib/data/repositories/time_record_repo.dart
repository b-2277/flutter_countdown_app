import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/time_record.dart';

class TimeRecordRepo extends ChangeNotifier {
  List<TimeRecord> _records = [];
  static const String _storageKey = 'time_records_data';

  // 初始化读取
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_storageKey);

    if (jsonString != null) {
      final List<dynamic> decodedList = jsonDecode(jsonString);
      _records = decodedList.map((e) => TimeRecord.fromJson(e)).toList();
      notifyListeners();
    }
  }

  // 保存到本地
  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = jsonEncode(_records.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, jsonString);
  }

  List<TimeRecord> getAll() => List.unmodifiable(_records);

  void add(TimeRecord record) {
    _records.insert(0, record);
    _saveToStorage(); // 保存
    notifyListeners();
  }
}