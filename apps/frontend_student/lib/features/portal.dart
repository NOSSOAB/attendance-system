import 'package:flutter/material.dart';
import '../core/auth/auth_session_controller.dart';
import '../core/api/portal_api.dart';
import '../core/demo/demo_mode.dart';
import '../shared/models/auth_session_model.dart';
import '../shared/models/school_model.dart';
import '../shared/models/user_role.dart';
import 'lecturer/lecturer_controller.dart';
import 'lecturer/lecturer_shell.dart';
import 'lecturer/lecturer_home_screen.dart' show LecturerHomeColors;
import 'student/student_controller.dart';
import 'student/student_shell.dart';
import 'student/sa_theme.dart';
import 'portal_scope.dart';
import 'lecturer_home/lecturer_home_screen.dart' as demo_teacher;
import 'student_home/student_home_screen.dart' as demo_student;

/// Both a fresh login and secure session restoration enter here.
class Portal extends StatefulWidget {
  const Portal({
    super.key,
    required this.session,
    required this.selectedSchool,
    this.api,
  });
  final AuthSessionModel session;
  final SchoolModel selectedSchool;
  final PortalApi? api;
  @override
  State<Portal> createState() => _PortalState();
}

class _PortalState extends State<Portal> with WidgetsBindingObserver {
  final _nav = GlobalKey<NavigatorState>();
  late final PortalController data;
  bool get student => widget.session.role == UserRole.student;
  @override
  void initState() {
    super.initState();
    if (feDemoMode) return;
    WidgetsBinding.instance.addObserver(this);
    final session = widget.session;
    final school = widget.selectedSchool;
    AuthSessionController.instance.activate(session, school);
    final api = widget.api ?? PortalApi(session.accessToken);
    data = student
        ? StudentController(session, school, api)
        : LecturerController(session, school, api);
    data.refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !widget.session.isExpired) {
      data.refresh();
    }
  }

  @override
  void dispose() {
    if (!feDemoMode) {
      WidgetsBinding.instance.removeObserver(this);
      data.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (feDemoMode) {
      return student
          ? demo_student.StudentHomeScreen(
              session: widget.session,
              selectedSchool: widget.selectedSchool,
            )
          : demo_teacher.LecturerHomeScreen(
              session: widget.session,
              selectedSchool: widget.selectedSchool,
            );
    }
    return Theme(
      data: student
          ? buildSaTheme()
          : ThemeData(
              useMaterial3: true,
              fontFamily: 'BeVietnamPro',
              colorScheme: ColorScheme.fromSeed(
                seedColor: LecturerHomeColors.primary,
              ),
              scaffoldBackgroundColor: LecturerHomeColors.background,
            ),
      child: PortalScope(
        controller: data,
        child: ListenableBuilder(
          listenable: data,
          builder: (ctx, child) {
            if (!data.ready) {
              return Scaffold(
                body: Center(
                  child: data.loading
                      ? const CircularProgressIndicator()
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              data.error ?? 'Không tải được dữ liệu',
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              onPressed: data.refresh,
                              child: const Text('Thử lại'),
                            ),
                            TextButton(
                              onPressed: data.logout,
                              child: const Text('Đăng xuất'),
                            ),
                          ],
                        ),
                ),
              );
            }
            return Column(
              children: [
                if (data.error != null || data.warning != null)
                  SafeArea(
                    bottom: false,
                    child: MaterialBanner(
                      content: Text(data.error ?? data.warning!),
                      actions: [
                        TextButton(
                          onPressed: data.refresh,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                Expanded(child: child!),
              ],
            );
          },
          child: NavigatorPopHandler<Object?>(
            onPopWithResult: (result) => _nav.currentState?.pop(result),
            child: Navigator(
              key: _nav,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => student
                    ? const StudentNavigationShell()
                    : const LecturerShellPage(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
