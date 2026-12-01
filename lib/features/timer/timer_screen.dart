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
import '../../core/widgets/smart_icon.dart'; // 👈 引入万能图标
import 'quick_timer_screen.dart';

class ActiveTimerData {
  final ActivityType type;
  final int targetSeconds;
  final int remainingSeconds;
  final DateTime? targetEndTime;
  final bool isPaused;
  final bool isAlarming;

  /// 响铃已经被用户关掉了。用于防止 ticker 下一秒又把
  /// `remainingSeconds == 0` 当成「刚刚结束」再响一次。
  final bool isAcknowledged;
  final String? todoId;

  ActiveTimerData({
    required this.type,
    required this.targetSeconds,
    required this.remainingSeconds,
    required this.targetEndTime,
    this.isPaused = false,
    this.isAlarming = false,
    this.isAcknowledged = false,
    this.todoId,
  });

  ActiveTimerData copyWith({
    int? remainingSeconds,
    DateTime? targetEndTime,
    bool? isPaused,
    bool? isAlarming,
    bool? isAcknowledged,
  }) {
    return ActiveTimerData(
      type: type,
      targetSeconds: targetSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      targetEndTime: targetEndTime ?? this.targetEndTime,
      isPaused: isPaused ?? this.isPaused,
      isAlarming: isAlarming ?? this.isAlarming,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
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

  final AndroidNotificationDetails _androidDetails = const AndroidNotificationDetails(
      'timer_channel_id',
      '倒计时提醒',
      channelDescription: '倒计时结束时的强提醒',
      importance: Importance.max,
      priority: Priority.high,
      playSound: false,
      // 全屏意图会在锁屏时被系统直接拉起，插件会把它当成一次点击，
      // 结果铃声可能刚响就被自动关掉；这里用普通横幅 + 明确按钮。
      fullScreenIntent: false,
      ongoing: false,
      autoCancel: true,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'stop_alarm',
          '停止铃声',
          showsUserInterface: true,
          cancelNotification: true,
        ),
      ]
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
        // 点横幅 / 点「停止铃声」都走这里：
        // 先真正停掉循环铃声，并把已经响完的计时器标记为已确认，
        // 否则 ticker 会在 1 秒内再次触发 _triggerAlarm。
        _dismissAlarm();

        final payload = response.payload;
        if (payload != null && payload.isNotEmpty && mounted) {
          context.read<TodoRepo>().remove(payload);
        }
      },
    );

    _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
  }

  /// 关掉当前所有铃声/横幅，并防止它们被 ticker 再次触发。
  void _dismissAlarm() {
    _audioPlayer.stop();
    _notificationsPlugin.cancelAll();

    if (!mounted) return;
    if (!_activeTimers.any((e) => e.isAlarming)) return;

    setState(() {
      _activeTimers = _activeTimers.map((task) {
        if (!task.isAlarming) return task;
        return task.copyWith(isAlarming: false, isAcknowledged: true);
      }).toList();
    });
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
      // 已暂停、正在响铃、已经手动关过铃声的计时器都不再重复触发。
      if (task.isPaused || task.isAlarming || task.isAcknowledged) {
        updatedList.add(task);
        continue;
      }

      if (task.targetEndTime != null) {
        final diff = task.targetEndTime!.difference(now).inSeconds;

        if (diff <= 0) {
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

  void _finishTimer(ActiveTimerData task) {
    if (task.targetSeconds > task.remainingSeconds) {
      final record = TimeRecord(
        id: const Uuid().v4(),
        activityType: task.type,
        startTime: DateTime.now().subtract(Duration(seconds: task.targetSeconds - task.remainingSeconds)),
        totalSeconds: task.targetSeconds - task.remainingSeconds,
      );
      context.read<TimeRecordRepo>().add(record);
    }

    // 在 App 里点红色停止键时，如果正在响铃，也必须把铃声停掉。
    if (task.isAlarming) {
      _dismissAlarm();
    }

    setState(() {
      _activeTimers.removeWhere((e) => e.type.id == task.type.id);
    });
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
                          child: SmartIcon(type.icon, color: type.color, size: 32), // 👈 换成 SmartIcon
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
          SmartIcon(task.type.icon, color: task.type.color, size: 40), // 👈 换成 SmartIcon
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
          Builder(
            builder: (context) {
              final isFinished = task.remainingSeconds <= 0;
              return Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE0E0E0))),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        isFinished ? Icons.play_arrow : (task.isPaused ? Icons.play_arrow : Icons.pause),
                        size: 24,
                      ),
                      color: task.isPaused ? Colors.green : const Color(0xFF5086CA),
                      disabledColor: Colors.green,
                      onPressed: isFinished ? null : () => _togglePause(task),
                    ),
                  ),
                  const SizedBox(width: 8),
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
          Icon(Icons.timer_outlined, color: Colors.grey, size: 40), // 👈 原生组件不动它
          SizedBox(width: 12),
          Expanded(
            child: Text("当前无活动，点击下方图标开始", style: TextStyle(color: Colors.grey, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}