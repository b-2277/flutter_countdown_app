import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:uuid/uuid.dart';
import '../../data/repositories/todo_repo.dart';
import '../../core/widgets/smart_icon.dart';
import '../category/icon_picker_screen.dart';
import '../category/color_picker_dialog.dart';

class TodoEditScreen extends StatefulWidget {
  const TodoEditScreen({super.key});

  @override
  State<TodoEditScreen> createState() => _TodoEditScreenState();
}

class _TodoEditScreenState extends State<TodoEditScreen> {
  late TextEditingController _nameController;
  late Color _selectedColor;
  dynamic _selectedIcon; // 👈 改成 dynamic 万能口袋
  int _targetMinutes = 25;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _selectedColor = const Color(0xFF5F5B99);
    _selectedIcon = Icons.search;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showCustomTimePicker() {
    int tempMinutes = _targetMinutes;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (bottomSheetContext) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(bottomSheetContext),
                      child: const Text("取消", style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ),
                    const Text("设置倒计时", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {
                        setState(() => _targetMinutes = tempMinutes == 0 ? 1 : tempMinutes);
                        Navigator.pop(bottomSheetContext);
                      },
                      child: const Text("确定", style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: CupertinoTimerPicker(
                  mode: CupertinoTimerPickerMode.hm,
                  initialTimerDuration: Duration(minutes: _targetMinutes),
                  onTimerDurationChanged: (Duration newDuration) {
                    tempMinutes = newDuration.inMinutes;
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("目标"),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              if (_nameController.text.trim().isEmpty) return;

              final newTodo = TodoItem(
                id: const Uuid().v4(),
                title: _nameController.text.trim(),
                icon: _selectedIcon,
                color: _selectedColor,
                targetMinutes: _targetMinutes,
              );
              Navigator.pop(context, newTodo);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          const Text("目标名称", style: TextStyle(color: Colors.grey, fontSize: 14)),
          TextField(
            controller: _nameController,
            style: const TextStyle(fontSize: 18),
            decoration: const InputDecoration(
              hintText: "输入目标名称",
              border: UnderlineInputBorder(),
            ),
          ),
          const SizedBox(height: 32),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("颜色", style: TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final newColor = await showDialog<Color>(
                          context: context,
                          builder: (context) => ColorPickerDialog(initialColor: _selectedColor),
                        );
                        if (newColor != null) setState(() => _selectedColor = newColor);
                      },
                      child: Container(width: 60, height: 60, color: _selectedColor),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("图标", style: TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final newIcon = await Navigator.push<dynamic>(
                          context,
                          MaterialPageRoute(builder: (context) => const IconPickerScreen()),
                        );
                        if (newIcon != null) {
                          setState(() {
                            _selectedIcon = newIcon;
                          });
                        }
                      },
                      child: Container(
                        width: 60, height: 60, alignment: Alignment.center,
                        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
                        child: SmartIcon(_selectedIcon, color: _selectedColor, size: 36),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          const Text("默认倒计时时长", style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 8),
          InkWell(
            onTap: _showCustomTimePicker,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("点击设置时间", style: TextStyle(fontSize: 16)),
                  Text(
                    "$_targetMinutes 分钟",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _selectedColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}