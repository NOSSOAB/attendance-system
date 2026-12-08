import 'package:flutter/material.dart';
import 'lecturer_attendance_screen.dart';
import 'lecturer_home_screen.dart';
import 'lecturer_notifications_screen.dart';
import 'lecturer_profile_screen.dart';
import 'lecturer_schedule_screen.dart';
import 'lecturer_stats_screen.dart';

void main() {
  runApp(const LecturerApp());
}

class LecturerApp extends StatelessWidget {
  const LecturerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cổng Giảng viên',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Be Vietnam Pro',
        colorScheme: ColorScheme.fromSeed(
          seedColor: LecturerHomeColors.primary,
          primary: LecturerHomeColors.primary,
          surface: LecturerHomeColors.surface,
        ),
      ),
      home: const LecturerShellPage(),
    );
  }
}

class LecturerShellPage extends StatefulWidget {
  const LecturerShellPage({super.key});

  @override
  State<LecturerShellPage> createState() => _LecturerShellPageState();
}

class _LecturerShellPageState extends State<LecturerShellPage> {
  int _tabIndex = 0;
  bool _showNotifications = false;
  bool _showStats = false;

  void _goToTab(int index) {
    setState(() {
      _tabIndex = index;
      _showNotifications = false;
      _showStats = false;
    });
  }

  void _openNotifications() {
    setState(() {
      _showNotifications = true;
      _showStats = false;
    });
  }

  void _openStats() {
    setState(() {
      _showStats = true;
      _showNotifications = false;
    });
  }

  void _closeSubPage() {
    setState(() {
      _showNotifications = false;
      _showStats = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showNotifications) {
      return LecturerNotificationsScreen(
        onBack: _closeSubPage,
        onOpenHome: () => _goToTab(0),
        onOpenSchedule: () => _goToTab(1),
        onOpenAttendance: () => _goToTab(2),
        onOpenProfile: () => _goToTab(3),
      );
    }

    if (_showStats) {
      return LecturerStatsScreen(
        onBack: _closeSubPage,
        onOpenHome: () => _goToTab(0),
        onOpenSchedule: () => _goToTab(1),
        onOpenAttendance: () => _goToTab(2),
        onOpenProfile: () => _goToTab(3),
      );
    }

    return switch (_tabIndex) {
      1 => LecturerScheduleScreen(
          onOpenHome: () => _goToTab(0),
          onOpenAttendance: () => _goToTab(2),
          onOpenProfile: () => _goToTab(3),
          onOpenNotifications: _openNotifications,
        ),
      2 => LecturerAttendanceScreen(
          onOpenHome: () => _goToTab(0),
          onOpenSchedule: () => _goToTab(1),
          onOpenProfile: () => _goToTab(3),
        ),
      3 => LecturerProfileScreen(
          onOpenHome: () => _goToTab(0),
          onOpenSchedule: () => _goToTab(1),
          onOpenAttendance: () => _goToTab(2),
          onOpenNotifications: _openNotifications,
          onOpenStats: _openStats,
        ),
      _ => LecturerHomeScreen(
          onOpenNotifications: _openNotifications,
          onOpenSchedule: () => _goToTab(1),
          onOpenAttendance: () => _goToTab(2),
          onOpenProfile: () => _goToTab(3),
          onOpenStats: _openStats,
        ),
    };
  }
}