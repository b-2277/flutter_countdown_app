import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/todo_repo.dart';
import 'todo_edit_screen.dart';

class GoalScreen extends StatelessWidget {
  // 👇 接收来自 main.dart 的跳转回调
  final VoidCallback onTaskStarted;

  const GoalScreen({super.key, required this.onTaskStarted});

  void _triggerTask(BuildContext context, TodoRepo repo, TodoItem todo) {
    // 1. 在后台启动倒计时
    repo.onStartTask?.call(todo.id, todo.title, todo.targetMinutes, todo.icon, todo.color);

    // 2. 触发跳转，瞬间切回活动页
    Future.microtask(() {
      onTaskStarted();
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<TodoRepo>();
    final todos = repo.getAll();

    return Scaffold(
      appBar: AppBar(title: const Text("目标")),
      body: todos.isEmpty
          ? const Center(
        child: Text(
          "暂无目标\n点击右下角 + 号开始",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, height: 1.5),
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.only(top: 8, bottom: 80),
        itemCount: todos.length,
        separatorBuilder: (context, index) => const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFF0F0F0)),
        itemBuilder: (context, index) {
          final todo = todos[index];
          return Dismissible(
            key: Key(todo.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => repo.remove(todo.id),
            // 👇 核心修改：使用 ListTile 的 onTap 取代 GestureDetector，让整行都能点
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              leading: Icon(todo.icon, color: todo.color, size: 32),
              title: Text(todo.title, style: const TextStyle(fontSize: 18, color: Colors.black87)),
              subtitle: Text("${todo.targetMinutes} 分钟", style: const TextStyle(fontSize: 13, color: Colors.grey)),
              // 👇 彻底删掉了 trailing 里的那个小圆圈
              onTap: () => _triggerTask(context, repo, todo),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<TodoItem>(
            context,
            MaterialPageRoute(builder: (context) => const TodoEditScreen()),
          );
          if (result != null) {
            repo.add(result);
          }
        },
        backgroundColor: const Color(0xFF5086CA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}