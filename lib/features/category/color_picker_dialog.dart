// lib/features/category/color_picker_dialog.dart
import 'package:flutter/material.dart';

class ColorPickerDialog extends StatefulWidget {
  final Color initialColor;
  const ColorPickerDialog({super.key, required this.initialColor});

  @override
  State<ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<ColorPickerDialog> {
  late double _r, _g, _b;

  @override
  void initState() {
    super.initState();
    _r = widget.initialColor.red.toDouble();
    _g = widget.initialColor.green.toDouble();
    _b = widget.initialColor.blue.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    Color currentColor = Color.fromARGB(255, _r.toInt(), _g.toInt(), _b.toInt());
    String hexCode = "#${currentColor.value.toRadixString(16).substring(2).toUpperCase()}";

    return AlertDialog(
      title: const Text("自定义"),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 颜色预览区
            Container(height: 80, color: currentColor),
            const SizedBox(height: 16),
            Text(hexCode, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            _buildSlider("R", _r, (v) => setState(() => _r = v)),
            _buildSlider("G", _g, (v) => setState(() => _g = v)),
            _buildSlider("B", _b, (v) => setState(() => _b = v)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("取消", style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, currentColor), // 返回选中的颜色
          child: const Text("确定"),
        ),
      ],
    );
  }

  Widget _buildSlider(String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        Expanded(
          child: Slider(
            value: value,
            min: 0,
            max: 255,
            activeColor: Colors.blueGrey,
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: 30, child: Text(value.toInt().toString())),
      ],
    );
  }
}