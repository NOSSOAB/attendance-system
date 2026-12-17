import 'dart:convert';
import 'package:frontend_student/features/face_verification/mobile_face_verification_screen.dart';
import 'package:frontend_student/features/student/student_leave_request_screen.dart';
import 'package:frontend_student/features/student/notifications_screen.dart';
import 'package:frontend_student/features/lecturer/lecturer_notifications_screen.dart';
import 'package:frontend_student/features/student/student_attendance_stats_screen.dart';
import 'package:frontend_student/features/lecturer/lecturer_stats_screen.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:frontend_student/features/portal.dart';
import 'package:frontend_student/features/portal_scope.dart';
import 'package:frontend_student/features/lecturer/lecturer_shell.dart';
import 'package:frontend_student/features/student/student_shell.dart';
import 'package:frontend_student/core/api/portal_api.dart';
import 'package:frontend_student/core/auth/auth_session_controller.dart';
import 'package:frontend_student/shared/models/auth_session_model.dart';
import 'package:frontend_student/shared/models/school_model.dart';
import 'package:frontend_student/shared/models/user_role.dart';

const school = SchoolModel(
  id: 1,
  code: 'HUCE',
  name: 'Hanoi University of Civil Engineering',
);
AuthSessionModel login(UserRole role) => AuthSessionModel(
  message: '',
  role: role,
  accessToken: 'test',
  tokenType: 'Bearer',
  expiresInSeconds: 300,
  expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
  user: const AuthUserProfileModel(
    id: 1,
    code: 'TEST',
    fullName: 'Test User',
    school: 'HUCE',
    faculty: null,
    className: null,
    dateOfBirth: null,
    citizenId: null,
    email: null,
  ),
);
Json sample() {
  const path = String.fromEnvironment('PORTAL_FIXTURE');
  if (path.isNotEmpty) return jsonDecode(File(path).readAsStringSync()) as Json;
  final today = dayKey(schoolNow());
  final slot = {
    'courseCode': 'A123',
    'courseName': 'Cơ học • Kỹ thuật xây dựng công trình',
    'classCode': 'K101',
    'credits': 3,
    'studentCount': 1,
    'scheduleId': 1,
    'totalSessions': 1,
    'room': 'H1',
    'timeLabel': 'T2 • 07:00 - 09:00',
    'timeRange': '07:00 - 09:00',
    'currentSessionStatus': {'code': 'open', 'label': 'Đang mở'},
  };
  return {
    '/students/profile': {
      'student': {
        'fullName': 'Sinh viên kiểm thử',
        'mssv': 'TEST',
        'className': 'K01',
        'facultyName': 'Khoa',
        'email': null,
      },
    },
    '/students/attendance-history': {
      'items': [
        {
          ...slot,
          'attendanceDate': today,
          'lecturerName': 'Giảng viên',
          'status': {'code': 'present'},
        },
      ],
    },
    '/students/notifications': {'items': []},
    '/students/schedule': {
      'items': [
        {
          ...slot,
          'dayLabel': today,
          'startTime': '07:00',
          'endTime': '09:00',
          'sessionId': 2,
          'lecturerName': 'Giảng viên',
          'canAttend': true,
        },
      ],
    },
    '/students/leave-requests': {'items': []},
    '/lecturers/classes': {
      'lecturer': {
        'fullName': 'Giảng viên kiểm thử',
        'lecturerCode': 'GV01',
        'faculty': 'Khoa',
      },
      'classes': [slot],
    },
    '/lecturers/statistics': {
      'classStatistics': [
        {...slot, 'okCount': 0, 'reviewCount': 0, 'absentCount': 1},
      ],
      'studentStatistics': [],
    },
    '/lecturers/calendar': {
      'items': [
        {'scheduleId': 1, 'date': today},
      ],
    },
    '/lecturers/notifications': {'items': []},
    '/lecturers/leave-requests': {'items': []},
    '/lecturers/classes/1': {
      'classInfo': slot,
      'currentSession': {
        'sessionId': 2,
        'status': {'code': 'open'},
      },
      'students': [
        {
          'studentId': 1,
          'mssv': 'TEST',
          'fullName': 'Sinh viên kiểm thử',
          'status': {'code': 'ABSENT'},
        },
      ],
    },
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final loader = FontLoader('BeVietnamPro');
    for (final weight in [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
    ]) {
      loader.addFont(rootBundle.load('assets/fonts/BeVietnamPro-$weight.ttf'));
    }
    await loader.load();
  });
  testWidgets('one tap opens the face screen without waiting for BLE or GPS', (
    tester,
  ) async {
    final fixture = sample();
    final api = PortalApi(
      'test',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        return http.Response.bytes(
          utf8.encode(jsonEncode(fixture[request.url.path])),
          200,
        );
      }),
    );
    addTearDown(AuthSessionController.instance.clear);
    await tester.pumpWidget(
      MaterialApp(
        home: Portal(
          session: login(UserRole.student),
          selectedSchool: school,
          api: api,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.text('Điểm danh ngay').first;
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(MobileFaceVerificationScreen), findsOneWidget);
    expect(find.textContaining('Đang tìm tín hiệu BLE'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    AuthSessionController.instance.clear();
  });

  for (final role in UserRole.values) {
    final student = role == UserRole.student;
    for (final width in [360.0, 412.0]) {
      testWidgets('Signed-in ${role.name} tabs at $width', (tester) async {
        final fixture = sample();
        final routes = <String>[];
        final api = PortalApi(
          'test',
          client: MockClient((request) async {
            expect(request.headers['Authorization'], 'Bearer test');
            expect(request.method, 'GET');
            final path = request.url.path;
            routes.add(path);
            expect(path, startsWith(student ? '/students/' : '/lecturers/'));
            expect(fixture, contains(path));
            return http.Response.bytes(
              utf8.encode(jsonEncode(fixture[path])),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }),
        );
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 800);
        addTearDown(tester.view.reset);
        addTearDown(AuthSessionController.instance.clear);
        await tester.pumpWidget(
          MaterialApp(
            home: Portal(
              session: login(role),
              selectedSchool: school,
              api: api,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(student ? StudentNavigationShell : LecturerShellPage),
          findsOneWidget,
        );

        if (student) {
          final leave = find.text('Xin phép').first;
          await tester.ensureVisible(leave);
          await tester.tap(leave);
          await tester.pumpAndSettle();
          expect(find.byType(StudentLeaveRequestScreen), findsOneWidget);
          Navigator.of(
            tester.element(find.byType(StudentLeaveRequestScreen)),
          ).pop();
          await tester.pumpAndSettle();
        }
        for (final label in [
          student ? 'Lịch học' : 'Lịch',
          'Điểm danh',
          'Hồ sơ',
          'Trang chủ',
        ]) {
          final tab = find.text(label).last;
          await tester.tap(tab);
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 120));
          }

          if (label == 'Điểm danh' && student) {
            await tester.pump(const Duration(seconds: 5));
            expect(find.textContaining('Xác thực thành công'), findsNothing);
            expect(routes, isNot(contains('/students/attendance/scan')));
          }
        }
        final stats = find
            .text(student ? 'Thống kê chuyên cần' : 'Thống kê')
            .first;
        await tester.ensureVisible(stats);
        await tester.tap(stats);
        await tester.pumpAndSettle();
        expect(
          find.byType(
            student ? StudentAttendanceStatsScreen : LecturerStatsScreen,
          ),
          findsOneWidget,
        );
        final page = find.byType(
          student ? StudentAttendanceStatsScreen : LecturerStatsScreen,
        );
        final nav = Navigator.of(tester.element(page));
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => student
                ? const NotificationsScreen()
                : const LecturerNotificationsScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(
            student ? NotificationsScreen : LecturerNotificationsScreen,
          ),
          findsOneWidget,
        );
        expect(routes, isNotEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        AuthSessionController.instance.clear();
      });
    }
  }
  test(
    'Refuses an unknown or missing role instead of selecting a dashboard',
    () {
      for (final role in [null, 'admin']) {
        expect(
          () => AuthSessionModel.fromJson({
            ...login(UserRole.student).toJson(),
            'role': role,
          }),
          throwsFormatException,
        );
      }
    },
  );
  for (final role in UserRole.values) {
    testWidgets(
      '${role.name} keeps attendance available when optional services fail',
      (tester) async {
        final data = sample();
        final student = role == UserRole.student;
        bool online = false;
        final api = PortalApi(
          'test',
          client: MockClient((request) async {
            final path = request.url.path;
            if (!online &&
                [
                  'notifications',
                  'leave-requests',
                  'statistics',
                  'attendance-history',
                ].contains(request.url.pathSegments.last)) {
              return http.Response('offline', 503);
            }
            return http.Response.bytes(
              utf8.encode(jsonEncode(data[path])),
              200,
            );
          }),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Portal(
              session: login(role),
              selectedSchool: school,
              api: api,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(student ? StudentNavigationShell : LecturerShellPage),
          findsOneWidget,
        );
        expect(find.textContaining('Chưa cập nhật:'), findsOneWidget);
        online = true;
        await tester.tap(find.text('Thử lại'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Chưa cập nhật:'), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
        AuthSessionController.instance.clear();
      },
    );
  }
  testWidgets('Unavailable API never shows a simulated home or acceptance', (
    tester,
  ) async {
    addTearDown(AuthSessionController.instance.clear);
    await tester.pumpWidget(
      MaterialApp(
        home: Portal(
          session: login(UserRole.student),
          selectedSchool: school,
          api: PortalApi(
            'test',
            client: MockClient(
              (_) async => http.Response('{"message":"offline"}', 503),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.text('offline'), findsOneWidget);
    expect(find.byType(StudentNavigationShell), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    AuthSessionController.instance.clear();
  });
}
