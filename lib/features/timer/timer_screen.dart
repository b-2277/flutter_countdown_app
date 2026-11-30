import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../data/models/activity_type.dart';
import '../../data/models/time_record.dart';
import '../../data/repositories/activity_type_repo.dart';
import '../../data/repositories/time_record_repo.dart';
import '../../data/repositories/todo_repo.dart';
import 'quick_timer_screen.dart';

class ActiveTimerData {
  final ActivityType type;
  final int targetSeconds;
  final int remainingSeconds;
  final DateTime? targetEndTime;
  final bool isPaused;
  final bool isAlarming;
  final String? todoId;

  ActiveTimerData({
    required this.type,
    required this.targetSeconds,
    required this.remainingSeconds,
    required this.targetEndTime,
    this.isPaused = false,
    this.isAlarming = false,
    this.todoId,
  });

  ActiveTimerData copyWith({
    int? remainingSeconds,
    DateTime? targetEndTime,
    bool? isPaused,
    bool? isAlarming,
  }) {
    return ActiveTimerData(
      type: type,
      targetSeconds: targetSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      targetEndTime: targetEndTime ?? this.targetEndTime,
      isPaused: isPaused ?? this.isPaused,
      isAlarming: isAlarming ?? this.isAlarming,
      todoId: todoId,
    );
  }
}

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with WidgetsBindingObserver {
  List<ActiveTimerData> _activeTimers = [];
  Timer? _ticker;

  final AudioPlayer _audioPlayer = AudioPlayer();
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  // 👇 修改1：解开通知封印，让横幅可点击
  final AndroidNotificationDetails _androidDetails = const AndroidNotificationDetails(
      'timer_channel_id',
      '倒计时提醒',
      channelDescription: '倒计时结束时的强提醒',
      importance: Importance.max,
      priority: Priority.high,
      playSound: false,
      fullScreenIntent: true,
      ongoing: false, // 允许滑动清除，允许点击
      autoCancel: true // 点击后自动消失
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTicker();
    _initNotifications();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TodoRepo>().onStartTask = (todoId, title, minutes, icon, color) {
        final tempType = ActivityType(
          id: const Uuid().v4(),
          name: title,
          icon: icon,
          color: color,
          targetMinutes: minutes,
        );

        final targetSecs = minutes * 60;
        setState(() {
          _activeTimers.add(ActiveTimerData(
            type: tempType,
            targetSeconds: targetSecs,
            remainingSeconds: targetSecs,
            targetEndTime: DateTime.now().add(Duration(seconds: targetSecs)),
            todoId: todoId,
          ));
        });
      };
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _initNotifications() async {
    const AndroidInitializationSettings initSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(android: initSettingsAndroid);

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // 1. 绝对关声音，清通知
        await _audioPlayer.stop();
        _notificationsPlugin.cancelAll();

        // 2. 从 payload 拿身份证，直接删目标页
        String? payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          if (mounted) {
            context.read<TodoRepo>().remove(payload);
          }
        }

        // 👇 原来的第 3 步彻底删掉！绝不改 isAlarming 的状态！
      },
    );

    _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _updateAllTimers();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateAllTimers();
    });
  }

  void _updateAllTimers() {
    if (_activeTimers.isEmpty) return;

    final now = DateTime.now();
    List<ActiveTimerData> updatedList = [];
    List<ActiveTimerData> newlyFinished = [];

    for (var task in _activeTimers) {
      if (task.isPaused || task.isAlarming) {
        updatedList.add(task);
        continue;
      }

      if (task.targetEndTime != null) {
        final diff = task.targetEndTime!.difference(now).inSeconds;

        if (diff <= 0) {
          // 归零：只标记响铃，留在活动页，不记账！
          final finished = task.copyWith(remainingSeconds: 0, isAlarming: true);
          updatedList.add(finished);
          newlyFinished.add(finished);
        } else {
          updatedList.add(task.copyWith(remainingSeconds: diff));
        }
      } else {
        updatedList.add(task);
      }
    }

    setState(() {
      _activeTimers = updatedList;
    });

    for (var finished in newlyFinished) {
      _triggerAlarm(finished);
    }
  }

  void _triggerAlarm(ActiveTimerData task) async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('alarm/alarm.wav'));
    } catch (e) {}

    // 👇 修改3：把 todoId 塞进 payload 里！这是目标页被删的唯一凭证。
    await _notificationsPlugin.show(
      task.type.id.hashCode,
      "时间到！",
      "【${task.type.name}】已结束，点我关闭铃声",
      NotificationDetails(android: _androidDetails),
      payload: task.todoId ?? '',
    );
  }

  void _startTimer(ActivityType type) {
    final exists = _activeTimers.any((e) => e.type.id == type.id);
    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("【${type.name}】已经在倒计时中了")),
      );
      return;
    }

    final targetSecs = type.targetMinutes * 60;

    setState(() {
      _activeTimers.add(ActiveTimerData(
        type: type,
        targetSeconds: targetSecs,
        remainingSeconds: targetSecs,
        targetEndTime: DateTime.now().add(Duration(seconds: targetSecs)),
      ));
    });
  }

  void _togglePause(ActiveTimerData task) {
    int index = _activeTimers.indexWhere((e) => e.type.id == task.type.id);
    if (index == -1 || _activeTimers[index].isAlarming) return;

    setState(() {
      final isPausing = !_activeTimers[index].isPaused;
      final newEndTime = isPausing
          ? _activeTimers[index].targetEndTime
          : DateTime.now().add(Duration(seconds: _activeTimers[index].remainingSeconds));

      _activeTimers[index] = _activeTimers[index].copyWith(
        isPaused: isPausing,
        targetEndTime: newEndTime,
      );
    });
  }

  // 👇 修改4：铁律一！红方块只管记账和清活动页。绝不碰铃声和目标！
  void _finishTimer(ActiveTimerData task) {
    // 1. 唯一记账点
    if (task.targetSeconds > task.remainingSeconds) {
      final record = TimeRecord(
        id: const Uuid().v4(),
        activityType: task.type,
        startTime: DateTime.now().subtract(Duration(seconds: task.targetSeconds - task.remainingSeconds)),
        totalSeconds: task.targetSeconds - task.remainingSeconds,
      );
      context.read<TimeRecordRepo>().add(record);
    }

    // 2. 清理活动页
    setState(() {
      _activeTimers.removeWhere((e) => e.type.id == task.type.id);
    });

    // 3. 绝对不写 _audioPlayer.stop()，铃声必须由用户去点通知关！
  }

  String _formatTime(int seconds) {
    final h = (seconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return "$h:$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    final types = context.watch<ActivityTypeRepo>().getAll();

    return Scaffold(
      appBar: AppBar(title: const Text("活动")),
      body: CustomScrollView(
        slivers: [
          if (_activeTimers.isEmpty)
            SliverToBoxAdapter(child: _buildEmptyTimerRow())
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildActiveTimerRow(_activeTimers[index]),
                childCount: _activeTimers.length,
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                childAspectRatio: 0.85,
                crossAxisSpacing: 4,
                mainAxisSpacing: 20,
              ),
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  final type = types[index];
                  final isRunning = _activeTimers.any((e) => e.type.id == type.id);
                  return GestureDetector(
                    onTap: () => _startTimer(type),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Opacity(
                          opacity: isRunning ? 0.7 : 1.0,
                          child: Icon(type.icon, color: type.color, size: 32),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          type.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: isRunning ? Colors.grey : const Color(0xFF333333),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
                childCount: types.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<int>(
            context,
            MaterialPageRoute(builder: (context) => const QuickTimerScreen()),
          );

          if (result != null && result > 0) {
            final tempType = ActivityType(
              id: const Uuid().v4(),
              name: "计时",
              icon: Icons.timer_outlined,
              color: const Color(0xFF5086CA),
              targetMinutes: result,
            );
            _startTimer(tempType);
          }
        },
        backgroundColor: const Color(0xFF5086CA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildActiveTimerRow(ActiveTimerData task) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Row(
        children: [
          Icon(task.type.icon, color: task.type.color, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.type.name, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatTime(task.remainingSeconds),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w300,
                        color: task.isPaused || task.isAlarming ? Colors.grey : Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        _formatTime(task.targetSeconds),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 👇 判断是否已经归零，决定按钮样式
          Builder(
            builder: (context) {
              final isFinished = task.remainingSeconds <= 0;

              return Row(
                children: [
                  // 暂停/继续/完成按钮（归零后显示不可点击的绿三角）
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE0E0E0))),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        isFinished
                            ? Icons.play_arrow
                            : (task.isPaused ? Icons.play_arrow : Icons.pause),
                        size: 24,
                      ),
                      color: task.isPaused ? Colors.green : const Color(0xFF5086CA),
                      disabledColor: Colors.green, // 禁用时依然是绿色
                      onPressed: isFinished ? null : () => _togglePause(task),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 红方块按钮
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE0E0E0))),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.stop, color: Colors.red, size: 24),
                      onPressed: () => _finishTimer(task),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTimerRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: const Row(
        children: [
          Icon(Icons.timer_outlined, color: Colors.grey, size: 40),
          SizedBox(width: 12),
          Expanded(
            child: Text("当前无活动，点击下方图标开始", style: TextStyle(color: Colors.grey, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}