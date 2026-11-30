import 'package:flutter/material.dart';
import '../../core/widgets/app_list_row.dart'; // 引入刚写的组件

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  final List<Map<String, dynamic>> _items = const [
    {'icon': Icons.settings, 'title': '设置'},
    {'icon': Icons.bar_chart, 'title': '报告'},
    {'icon': Icons.person_outline, 'title': '账户'},
    {'icon': Icons.lightbulb_outline, 'title': '帮助'},
    {'icon': Icons.cloud_upload_outlined, 'title': '备份/还原'},
    {'icon': Icons.info_outline, 'title': '关于'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("更多")),
      body: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          return AppListRow(
            icon: item['icon'],
            title: item['title'],
          );
        },
      ),
    );
  }
}