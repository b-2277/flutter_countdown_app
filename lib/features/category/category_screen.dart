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
          return Dismissible(
            key: Key(type.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              child: const Icon(Icons.delete, color: Colors.white, size: 32),
            ),
            onDismissed: (direction) => repo.remove(type.id),
            child: Material(
              color: Colors.white,
              child: InkWell(
                onTap: () => _navigateToEdit(context, repo, type),
                child: AppListRow(
                  icon: type.icon, // AppListRow 内部会自动处理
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
          repo.update(result);
        }
      }
    }
  }
}