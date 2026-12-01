import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/time_record_repo.dart';
import '../../data/models/time_record.dart';
import '../../core/widgets/smart_icon.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  DateTime _selectedDate = DateTime.now();

  void _changeDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }

  String _formatDuration(int totalSeconds) {
    if (totalSeconds == 0) return "0 分钟";
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    if (h > 0) {
      return "$h 小时 $m 分钟";
    }
    return "$m 分钟";
  }

  @override
  Widget build(BuildContext context) {
    final allRecords = context.watch<TimeRecordRepo>().getAll();

    // 过滤出当天的记录
    final dailyRecords = allRecords.where((record) {
      return _isSameDay(record.startTime, _selectedDate);
    }).toList();

    // 按开始时间排序
    dailyRecords.sort((a, b) => a.startTime.compareTo(b.startTime));

    int totalSeconds = dailyRecords.fold(0, (sum, record) => sum + record.totalSeconds);
    String dateString = "${_selectedDate.month}月${_selectedDate.day}日";

    return Scaffold(
      appBar: AppBar(title: const Text("统计")),
      body: Column(
        children: [
          // 👇 顶部日期切换栏
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: Colors.black54),
                  onPressed: () => _changeDate(-1),
                ),
                SizedBox(
                  width: 100,
                  child: Text(
                    dateString,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: Colors.black54),
                  onPressed: () => _changeDate(1),
                ),
              ],
            ),
          ),

          // 👇 当日总时长汇总
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("时间总计：", style: TextStyle(color: Colors.grey, fontSize: 15)),
                Text(
                  _formatDuration(totalSeconds),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF5086CA)),
                ),
              ],
            ),
          ),

          // 👇 核心：24小时极简时间轴
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // 时间轴主体
                LayoutBuilder(
                  builder: (context, constraints) {
                    final double width = constraints.maxWidth;
                    return SizedBox(
                      height: 40,
                      child: Stack(
                        children: [
                          // 底层灰色横线
                          Positioned(
                            top: 10,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          // 遍历记录，涂上颜色
                          ...dailyRecords.map((record) {
                            // 计算起始时间在一天中的百分比 (0.0 到 1.0)
                            final startSecs = record.startTime.hour * 3600 + record.startTime.minute * 60 + record.startTime.second;
                            final startRatio = startSecs / 86400; // 86400 是一天的总秒数

                            // 计算宽度百分比
                            final widthRatio = record.totalSeconds / 86400;

                            // 转换为实际像素位置
                            final leftPosition = startRatio * width;
                            // 设置一个最小宽度，防止时间太短（比如1分钟）肉眼看不见
                            final blockWidth = widthRatio * width < 4 ? 4.0 : widthRatio * width;

                            return Positioned(
                              top: 10,
                              left: leftPosition,
                              child: GestureDetector(
                                onTap: () {
                                  // 点击色块，弹出一个极简的底部提示
                                  _showRecordDetails(record);
                                },
                                child: Container(
                                  height: 20,
                                  width: blockWidth,
                                  decoration: BoxDecoration(
                                    color: record.activityType.color,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    );
                  },
                ),
                // 底部时间刻度标识
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("0:00", style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text("6:00", style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text("12:00", style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text("18:00", style: TextStyle(fontSize: 11, color: Colors.grey)),
                      Text("24:00", style: TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),

          // 👇 下方流水账明细
          Expanded(
            child: dailyRecords.isEmpty
                ? const Center(
              child: Text(
                "今天还没有任何记录",
                style: TextStyle(color: Colors.grey),
              ),
            )
                : ListView.builder(
              itemCount: dailyRecords.length,
              itemBuilder: (context, index) {
                final record = dailyRecords[index];
                return _buildRecordRow(record);
              },
            ),
          ),
        ],
      ),
    );
  }

  // 点击时间轴色块弹窗
  void _showRecordDetails(TimeRecord record) {
    String startTimeStr = "${record.startTime.hour.toString().padLeft(2, '0')}:${record.startTime.minute.toString().padLeft(2, '0')}";
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              SmartIcon(record.activityType.icon, color: record.activityType.color, size: 40),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(record.activityType.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text("$startTimeStr 开始 · 持续 ${_formatDuration(record.totalSeconds)}", style: const TextStyle(color: Colors.grey)),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  // 构建单行记录（保留，让下方有明细）
  Widget _buildRecordRow(TimeRecord record) {
    String startTimeStr = "${record.startTime.hour.toString().padLeft(2, '0')}:${record.startTime.minute.toString().padLeft(2, '0')}";

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: SmartIcon(record.activityType.icon, color: record.activityType.color, size: 32),
        title: Text(record.activityType.name, style: const TextStyle(fontSize: 16, color: Colors.black87)),
        subtitle: Text("$startTimeStr 开始", style: const TextStyle(fontSize: 13, color: Colors.grey)),
        trailing: Text(
          _formatDuration(record.totalSeconds),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
      ),
    );
  }
}