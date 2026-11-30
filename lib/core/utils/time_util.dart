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

  // 👇 核心修改区：统一高度到约 76 - 80
  listTileTheme: const ListTileThemeData(
    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16), // 上下留白 16
    minVerticalPadding: 18, // 强制最小上下内边距
    iconColor: Colors.black54,
    textColor: Colors.black87,
    titleTextStyle: TextStyle(fontSize: 18, color: Colors.black87),
    subtitleTextStyle: TextStyle(fontSize: 14, color: Colors.grey),
  ),
);