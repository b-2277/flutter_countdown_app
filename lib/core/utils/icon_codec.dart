// 图标是运行时从本地存储里还原的，无法声明成 const；
// 发布构建如果开启了图标裁剪，需要加 --no-tree-shake-icons。
// ignore_for_file: non_const_argument_for_const_parameter
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// 图标的 JSON 序列化 / 反序列化。
///
/// 本项目允许用户从 Material 图标和 Font Awesome 图标中任选一个，
/// 所以字段类型只能是 `dynamic`。这里把「图标来自哪套字体」也一起存下来，
/// 避免再次出现「把 Material 的 IconData 强转成 FaIconData」导致的崩溃。
const String _kFontAwesome = 'fontAwesome';
const String _kMaterial = 'material';

const String _kFaFamily = 'FontAwesomeSolid';
const String _kFaPackage = 'font_awesome_flutter';
const String _kMaterialFamily = 'MaterialIcons';

/// 把图标编码成可以放进 SharedPreferences 的字段。
Map<String, dynamic> encodeIcon(dynamic icon) {
  if (icon is FaIconData) {
    return {
      'iconType': _kFontAwesome,
      'iconCodePoint': icon.codePoint,
      'iconFontFamily': icon.fontFamily,
      'iconFontPackage': icon.fontPackage,
    };
  }
  if (icon is IconData) {
    return {
      'iconType': _kMaterial,
      'iconCodePoint': icon.codePoint,
      'iconFontFamily': icon.fontFamily,
      'iconFontPackage': icon.fontPackage,
    };
  }
  return encodeIcon(Icons.help_outline);
}

/// 从旧数据里恢复图标。
///
/// 兼容三种历史格式：
/// 1. 旧版 Material：`iconCodePoint` + `iconFontFamily`（没有 `iconType`）
/// 2. 损坏的过渡版：只有 `iconCodePoint`（没有字体信息）
/// 3. 当前版：带 `iconType` / `iconFontFamily` / `iconFontPackage`
dynamic decodeIcon(Map<String, dynamic> json) {
  final codePoint = json['iconCodePoint'];
  if (codePoint is! int) return Icons.help_outline;

  final type = json['iconType'] as String?;
  final family = json['iconFontFamily'] as String?;
  final fontPackage = json['iconFontPackage'] as String?;

  final isFontAwesome = type == _kFontAwesome ||
      (type == null && (family?.startsWith('FontAwesome') ?? false));

  if (isFontAwesome) {
    final data = IconData(
      codePoint,
      fontFamily: family ?? _kFaFamily,
      fontPackage: fontPackage ?? _kFaPackage,
    );
    return FaIconData(data);
  }

  return IconData(
    codePoint,
    fontFamily: family ?? _kMaterialFamily,
    fontPackage: fontPackage,
  );
}
