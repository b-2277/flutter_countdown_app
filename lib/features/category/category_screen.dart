import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/activity_type_repo.dart';
import '../../data/models/activity_type.dart';
import '../../core/widgets/app_list_row.dart';
import 'category_edit_screen.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ActivityTypeRepo>();
    final types = repo.getAll();

    return Scaffold(
      appBar: AppBar(title: const Text("类别")),
      body: ListView.builder(
        itemCount: types.length,
        itemBuilder: (context, index) {
          final type = types[index];

          // 核心：使用 Dismissible 实现左滑删除
          return Dismissible(
            key: Key(type.id),
            direction: DismissDirection.endToStart, // 只允许从右向左滑
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              child: const Icon(Icons.delete, color: Colors.white, size: 32),
            ),
            onDismissed: (direction) {
              // 滑动删除后的逻辑
              repo.remove(type.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('已删除 "${type.name}"'), duration: const Duration(seconds: 1)),
              );
            },
            child: Material(
              color: Colors.white, // 必须有底色，否则滑动时下面会透出来
              child: InkWell(
                onTap: () => _navigateToEdit(context, repo, type), // 点击进入编辑
                child: AppListRow(
                  icon: type.icon,
                  iconColor: type.color,
                  title: type.name,
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToEdit(context, repo, null),
        backgroundColor: const Color(0xFF5086CA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }

  Future<void> _navigateToEdit(BuildContext context, ActivityTypeRepo repo, ActivityType? existingType) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute<dynamic>(
        builder: (context) => CategoryEditScreen(existingType: existingType),
      ),
    );

    if (result != null) {
      if (result == 'delete' && existingType != null) {
        repo.remove(existingType.id);
      } else if (result is ActivityType) {
        if (existingType == null) {
          repo.add(result);
        } else {
          repo.update(result); // 更新修改后的类别
        }
      }
    }
  }
}