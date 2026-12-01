import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/activity_type.dart';
import '../../core/widgets/smart_icon.dart';
import 'icon_picker_screen.dart';
import 'color_picker_dialog.dart';

class CategoryEditScreen extends StatefulWidget {
  final ActivityType? existingType;

  const CategoryEditScreen({super.key, this.existingType});

  @override
  State<CategoryEditScreen> createState() => _CategoryEditScreenState();
}

class _CategoryEditScreenState extends State<CategoryEditScreen> {
  late TextEditingController _nameController;
  late Color _selectedColor;
  dynamic _selectedIcon; // 👈 改成 dynamic 万能口袋
  int _targetMinutes = 25;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingType?.name ?? "");
    _selectedColor = widget.existingType?.color ?? const Color(0xFF5F5B99);
    _selectedIcon = widget.existingType?.icon ?? Icons.search;
    _targetMinutes = widget.existingType?.targetMinutes ?? 25;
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
    bool isEditing = widget.existingType != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("类别"),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: () => Navigator.pop(context, 'delete'),
            ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              if (_nameController.text.trim().isEmpty) return;
              final newType = ActivityType(
                id: isEditing ? widget.existingType!.id : const Uuid().v4(),
                name: _nameController.text.trim(),
                icon: _selectedIcon,
                color: _selectedColor,
                targetMinutes: _targetMinutes,
              );
              Navigator.pop(context, newType);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          const Text("名称", style: TextStyle(color: Colors.grey, fontSize: 14)),
          TextField(
            controller: _nameController,
            style: const TextStyle(fontSize: 18),
            decoration: const InputDecoration(
              hintText: "输入类别名称",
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
                            _selectedIcon = newIcon; // 👈 直接存，不强转
                          });
                        }
                      },
                      child: Container(
                        width: 60, height: 60, alignment: Alignment.center,
                        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
                        // 用 SmartIcon 同时兼容 Material / Font Awesome，避免强转崩溃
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