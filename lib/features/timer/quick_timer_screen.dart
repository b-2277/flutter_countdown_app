import 'package:flutter/material.dart';

class QuickTimerScreen extends StatefulWidget {
  const QuickTimerScreen({super.key});

  @override
  State<QuickTimerScreen> createState() => _QuickTimerScreenState();
}

class _QuickTimerScreenState extends State<QuickTimerScreen> {
  final TextEditingController _timeController = TextEditingController(text: "15");
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // 核心：页面加载完成后，自动获取焦点，瞬间弹出数字键盘
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
      // 将光标放到文字最后面
      _timeController.selection = TextSelection.fromPosition(
        TextPosition(offset: _timeController.text.length),
      );
    });
  }

  @override
  void dispose() {
    _timeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    int minutes = int.tryParse(_timeController.text) ?? 15;
    if (minutes <= 0) minutes = 1;
    Navigator.pop(context, minutes); // 把时间传回上一页
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF5086CA), // 全局蓝
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, size: 28),
            onPressed: _submit,
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            // 改成居中
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _timeController,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center, // 数字居中
                      style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w200, color: Colors.black87), // 字体更大
                      decoration: const InputDecoration(
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey, width: 1),
                        ),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey, width: 1),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF5086CA), width: 2),
                        ),
                        hintText: "0",
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 20, left: 12),
                    child: Text("分钟", style: TextStyle(fontSize: 20, color: Colors.grey)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}