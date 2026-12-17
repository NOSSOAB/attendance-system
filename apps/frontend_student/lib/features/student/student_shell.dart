import 'student_controller.dart';

import 'package:flutter/material.dart';
import 'notifications_screen.dart';

import 'student_attendance_screen.dart';
import 'student_home_screen.dart';
import 'student_leave_request_screen.dart';
import 'student_profile_screen.dart';
import 'student_schedule_screen.dart';

class StudentNavigationShell extends StatefulWidget {
  const StudentNavigationShell({super.key});

  @override
  State<StudentNavigationShell> createState() => _StudentNavigationShellState();
}

class _StudentNavigationShellState extends State<StudentNavigationShell> {
  int _tabIndex = 0;
  bool _startImmediately = false;

  void _openLeaveRequest({
    LeaveClassOption? initialClass,
    String? requestType,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentLeaveRequestScreen(
          initialClass: initialClass,
          initialRequestType: requestType,
        ),
      ),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(
          onOpenAttendance: () {
            Navigator.of(context).pop();
            _attend();
          },
          onOpenSchedule: () {
            Navigator.of(context).pop();
            setState(() => _tabIndex = 1);
          },
          onOpenLeaveRequest: () {
            Navigator.of(context).pop();
            _openLeaveRequest();
          },
        ),
      ),
    );
  }

  void _home() {
    final student = studentOf(context, watch: false);
    student.selectedSessionId = null;
    setState(() => _tabIndex = 0);
    student.refresh();
  }

  void _attend({bool selected = false, bool start = false}) {
    final student = studentOf(context, watch: false);
    if (!selected) student.selectedSessionId = null;
    setState(() {
      _startImmediately = start;
      _tabIndex = 2;
    });
    student.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final student = studentOf(context);
    if (_tabIndex == 1) {
      return StudentScheduleScreen(
        onBackToHome: _home,
        onOpenAttendance: _attend,
        onStartAttendance: () => _attend(selected: true, start: true),
        onOpenProfile: () => setState(() => _tabIndex = 3),
      );
    }

    if (_tabIndex == 2) {
      return StudentAttendanceScreen(
        startImmediately: _startImmediately,
        onBackToHome: _home,
        onOpenSchedule: () => setState(() => _tabIndex = 1),
        onOpenProfile: () => setState(() => _tabIndex = 3),
      );
    }

    if (_tabIndex == 3) {
      return StudentProfileScreen(
        onLogout: student.logout,
        onOpenNotifications: _openNotifications,
        onBackToHome: _home,
        onOpenSchedule: () => setState(() => _tabIndex = 1),
        onOpenAttendance: _attend,
      );
    }

    return StudentHomeScreen(
      onStartAttendance: () => _attend(start: true),
      onOpenSchedule: () => setState(() => _tabIndex = 1),
      onOpenAttendance: _attend,
      onOpenProfile: () => setState(() => _tabIndex = 3),
      onOpenNotifications: _openNotifications,
      onOpenLeaveRequest: () => _openLeaveRequest(),
    );
  }
}
