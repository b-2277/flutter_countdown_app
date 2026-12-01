import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/activity_type_repo.dart';
import 'data/repositories/time_record_repo.dart';
import 'data/repositories/todo_repo.dart';

import 'features/timer/timer_screen.dart';
import 'features/statistics/statistics_screen.dart';
import 'features/category/category_screen.dart';
import 'features/goal/goal_screen.dart';
import 'features/setting/setting_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final activityRepo = ActivityTypeRepo();
  await activityRepo.init();

  final timeRepo = TimeRecordRepo();
  await timeRepo.init();

  final todoRepo = TodoRepo();
  await todoRepo.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: activityRepo),
        ChangeNotifierProvider.value(value: timeRepo),
        ChangeNotifierProvider.value(value: todoRepo),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "TimeLogger",
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // 👇 救命的初始化在这里！
    _pages = [
      const TimerScreen(),
      const StatisticsScreen(),
      const CategoryScreen(),
      GoalScreen(
        onTaskStarted: () {
          // 当在目标页点击开始时，自动跳转到活动页 (索引 0)
          setState(() {
            _selectedIndex = 0;
          });
        },
      ),
      const SettingScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        height: 80,
        decoration: const BoxDecoration(
          color: Color(0xFF2C313A),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(0, Icons.timer_outlined, Icons.timer),
              _buildNavItem(1, Icons.bar_chart, Icons.bar_chart),
              _buildNavItem(2, Icons.format_list_bulleted, Icons.format_list_bulleted),
              _buildNavItem(3, Icons.gps_fixed, Icons.gps_fixed),
              _buildNavItem(4, Icons.more_horiz, Icons.more_horiz),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF404754) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          isSelected ? activeIcon : icon,
          color: isSelected ? Colors.white : const Color(0xFF8B95A5),
          size: 32,
        ),
      ),
    );
  }
}