import 'package:flutter/material.dart';

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  primaryColor: const Color(0xFF5086CA),
  colorScheme: ColorScheme.light(
    primary: const Color(0xFF5086CA),
    secondary: const Color(0xFF93C5FD),
  ),
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF5086CA),
    foregroundColor: Colors.white,
    elevation: 0,
    toolbarHeight: 80,
    titleSpacing: 20,
    titleTextStyle: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w400,
      color: Colors.white,
    ),
  ),

  // 全局列表主题配置
  listTileTheme: const ListTileThemeData(
    contentPadding: EdgeInsets.symmetric(horizontal: 20), // 左右留白
    minVerticalPadding: 24, // 强制上下撑开高度，让行高绝对一致
    iconColor: Colors.black54,
    textColor: Colors.black87,
    titleTextStyle: TextStyle(fontSize: 18, color: Colors.black87),
    subtitleTextStyle: TextStyle(fontSize: 14, color: Colors.grey),
  ),
);