import 'package:flutter/material.dart';

class ActivityType {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int targetMinutes;

  ActivityType({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.targetMinutes = 25,
  });

  // 转成 JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'iconCodePoint': icon.codePoint,
    'iconFontFamily': icon.fontFamily,
    'colorValue': color.toARGB32(),
    'targetMinutes': targetMinutes,
  };

  // 从 JSON 还原
  factory ActivityType.fromJson(Map<String, dynamic> json) => ActivityType(
    id: json['id'],
    name: json['name'],
    icon: IconData(
      json['iconCodePoint'],
      fontFamily: json['iconFontFamily'],
    ),
    color: Color(json['colorValue']),
    targetMinutes: json['targetMinutes'] ?? 25,
  );
}