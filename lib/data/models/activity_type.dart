import 'package:flutter/material.dart';
import '../../core/utils/icon_codec.dart';

class ActivityType {
  final String id;
  final String name;

  /// Material 的 [IconData] 或 Font Awesome 的 `FaIconData`。
  /// 渲染时统一交给 SmartIcon 判断，不要强转。
  final dynamic icon;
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
        ...encodeIcon(icon),
        'colorValue': color.toARGB32(),
        'targetMinutes': targetMinutes,
      };

  // 从 JSON 还原（兼容旧版只存 codePoint 的数据）
  factory ActivityType.fromJson(Map<String, dynamic> json) => ActivityType(
        id: json['id'],
        name: json['name'],
        icon: decodeIcon(json),
        color: Color(json['colorValue']),
        targetMinutes: json['targetMinutes'] ?? 25,
      );
}
