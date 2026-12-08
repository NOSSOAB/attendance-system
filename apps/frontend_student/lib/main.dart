import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/auth/auth_session_controller.dart';
import 'features/auth/login_screen.dart';
import 'notifications_screen.dart';
import 'sa_theme.dart';
import 'shared/storage/auth_persistence_service.dart';
import 'student_attendance_screen.dart';
import 'student_home_screen.dart';
import 'student_leave_request_screen.dart';
import 'student_profile_screen.dart';
import 'student_schedule_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const StudentAttendanceApp());
}

class StudentAttendanceApp extends StatefulWidget {
  const StudentAttendanceApp({super.key});

  @override
  State<StudentAttendanceApp> createState() => _StudentAttendanceAppState();
}

class _StudentAttendanceAppState extends State<StudentAttendanceApp>
    with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();
  AuthSessionContext? _handledExpiry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AuthSessionController.instance.addListener(_handleExpiredSession);
  }

  Future<void> _handleExpiredSession() async {
    final expired = AuthSessionController.instance.expired;
    if (expired == null || identical(expired, _handledExpiry)) return;
    _handledExpiry = expired;
    try {
      await AuthPersistenceService().clearSavedSessionKeepingContext(
        school: expired.school,
        role: expired.session.role,
        identifier: expired.session.user.code,
      );
    } catch (_) {
      // Expired credentials cannot be used even if secure storage is unavailable.
    } finally {
      if (mounted &&
          identical(AuthSessionController.instance.expired, expired)) {
        _navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => LoginScreen(
              selectedSchool: expired.school,
              selectedRole: expired.session.role,
              initialIdentifier: expired.session.user.code,
            ),
          ),
          (_) => false,
        );
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AuthSessionController.instance.checkExpiry();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AuthSessionController.instance.removeListener(_handleExpiredSession);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'HUCE Smart Attendance',
      debugShowCheckedModeBanner: false,
      theme: buildSaTheme(),
      home: const StudentNavigationShell(),
    );
  }
}

class StudentNavigationShell extends StatefulWidget {
  const StudentNavigationShell({super.key});

  @override
  State<StudentNavigationShell> createState() => _StudentNavigationShellState();
}

class _StudentNavigationShellState extends State<StudentNavigationShell> {
  int _tabIndex = 0;

  void _openLeaveRequest({LeaveClassOption? initialClass, String? requestType}) {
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

  @override
  Widget build(BuildContext context) {
    if (_tabIndex == 1) {
      return StudentScheduleScreen(
        onBackToHome: () => setState(() => _tabIndex = 0),
        onOpenAttendance: () => setState(() => _tabIndex = 2),
        onOpenProfile: () => setState(() => _tabIndex = 3),
      );
    }

    if (_tabIndex == 2) {
      return StudentAttendanceScreen(
        onBackToHome: () => setState(() => _tabIndex = 0),
        onOpenSchedule: () => setState(() => _tabIndex = 1),
        onOpenProfile: () => setState(() => _tabIndex = 3),
      );
    }

    if (_tabIndex == 3) {
      return StudentProfileScreen(
        onBackToHome: () => setState(() => _tabIndex = 0),
        onOpenSchedule: () => setState(() => _tabIndex = 1),
        onOpenAttendance: () => setState(() => _tabIndex = 2),
      );
    }

    return StudentHomeScreen(
      onOpenSchedule: () => setState(() => _tabIndex = 1),
      onOpenAttendance: () => setState(() => _tabIndex = 2),
      onOpenProfile: () => setState(() => _tabIndex = 3),
      onOpenNotifications: _openNotifications,
      onOpenLeaveRequest: () => _openLeaveRequest(),
    );
  }
}