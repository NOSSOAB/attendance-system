import 'lecturer_controller.dart';
import 'package:flutter/material.dart';
import 'lecturer_attendance_screen.dart';
import 'lecturer_home_screen.dart';
import 'lecturer_notifications_screen.dart';
import 'lecturer_profile_screen.dart';
import 'lecturer_schedule_screen.dart';
import 'lecturer_stats_screen.dart';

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
    if (index != 2) lecturerOf(context, watch: false).refresh();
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
    final store = lecturerOf(context);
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
        onLogout: store.logout,
        onOpenHome: () => _goToTab(0),
        onOpenSchedule: () => _goToTab(1),
        onOpenAttendance: () => _goToTab(2),
        onOpenNotifications: _openNotifications,
        onOpenStats: _openStats,
      ),
      _ => LecturerHomeScreen(
        lecturerName: store.profile['fullName'],
        lecturerCode: store.profile['lecturerCode'],
        department: store.profile['faculty'] ?? store.school.name,
        unreadNotifications: store.unread,
        onOpenNotifications: _openNotifications,
        onOpenSchedule: () => _goToTab(1),
        onOpenAttendance: () => _goToTab(2),
        onOpenProfile: () => _goToTab(3),
        onOpenStats: _openStats,
      ),
    };
  }
}
