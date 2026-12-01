// lib/core/widgets/app_list_row.dart
import 'package:flutter/material.dart';
import 'smart_icon.dart';

class AppListRow extends StatelessWidget {
  final dynamic icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const AppListRow({
    super.key,
    required this.icon,
    this.iconColor = Colors.black54,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 强制锁定高度为 80
        SizedBox(
          height: 80,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                // 左侧图标（统一尺寸 40）
                SmartIcon(icon, color: iconColor, size: 40),
                const SizedBox(width: 16),
                // 中间标题和副标题
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 18, color: Colors.black87),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ]
                    ],
                  ),
                ),
                // 右侧内容（如果有）
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
        // 贯穿全屏的浅灰色底线
        const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
      ],
    );
  }
}