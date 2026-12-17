import 'dart:convert';

import 'package:http/http.dart' as http;

/// In-memory API for the standalone FE preview. Unknown routes fail locally;
/// no request can reach the internet or a production database.
class DemoApiClient extends http.BaseClient {
  DemoApiClient._();
  static final instance = DemoApiClient._();

  String studentCode = '9000001';
  String lecturerCode = 'GV001';
  String schoolCode = 'HUCE';
  final Map<String, _DemoSchoolState> _schoolStates = {};

  _DemoSchoolState get _state =>
      _schoolStates.putIfAbsent(schoolCode, _DemoSchoolState.new);
  bool get studentCheckedIn => _state.studentCheckedIn;
  Map<int, bool> get openClasses => _state.openClasses;
  Set<int> get createdClasses => _state.createdClasses;
  Map<int, bool> get readNotifications => _state.readNotifications;
  Map<int, String> get studentStatuses => _state.studentStatuses;

  void markStudentAttendance() => _state.studentCheckedIn = true;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final path = request.url.path;
    final method = request.method;
    final body = request is http.Request && request.body.isNotEmpty
        ? jsonDecode(request.body) as Map<String, dynamic>
        : <String, dynamic>{};
    Object payload;
    var status = 200;

    if (method == 'GET' && path == '/schools') {
      payload = [
        {'id': 1, 'code': 'HUCE', 'name': 'Đại học Xây dựng Hà Nội'},
        {'id': 2, 'code': 'HUST', 'name': 'Đại học Bách khoa Hà Nội'},
      ];
    } else if (method == 'POST' && path == '/auth/login') {
      final requestedSchool = body['schoolCode'];
      final role = body['role'] ?? 'student';
      final identifier = (body['identifier'] as String?) ?? '';
      final password = body['password'];
      if (!['HUCE', 'HUST'].contains(requestedSchool) ||
          !['student', 'lecturer'].contains(role) ||
          identifier.trim().isEmpty ||
          password is! String ||
          password.length < 6) {
        payload = {'message': 'Thông tin đăng nhập demo không hợp lệ'};
        status = 400;
      } else {
        schoolCode = requestedSchool as String;
        if (role == 'lecturer') {
          lecturerCode = identifier;
        } else {
          studentCode = identifier;
        }
        payload = {
          'message': 'Đăng nhập bản xem giao diện',
          'role': role,
          'accessToken': 'offline-demo-$role',
          'tokenType': 'Bearer',
          'expiresInSeconds': 86400,
          'expiresAt': DateTime.now()
              .toUtc()
              .add(const Duration(days: 1))
              .toIso8601String(),
          'user': {
            'id': role == 'lecturer' ? 21 : 31,
            'code': identifier,
            'fullName': role == 'lecturer'
                ? 'Giảng viên Demo'
                : 'Sinh viên Demo',
            'school': schoolCode,
            'faculty': 'Công nghệ thông tin',
            'class': '65CNTT1',
            'email': 'demo@example.invalid',
          },
        };
      }
    } else if (method == 'POST' && path == '/auth/forgot-password') {
      payload = {
        'message':
            'Bản demo không có mật khẩu thật. Hãy nhập bất kỳ mật khẩu từ 6 ký tự để xem giao diện.',
      };
    } else if (method == 'GET' && path == '/students/home') {
      payload = _studentHome();
    } else if (method == 'GET' && path == '/students/schedule') {
      final date =
          DateTime.tryParse(request.url.queryParameters['date'] ?? '') ??
          DateTime.now();
      final view = request.url.queryParameters['view'] ?? 'day';
      payload = {
        'view': view,
        'anchorDate': _date(date),
        'scheduleCount': 2,
        'items': _studentSchedule(date, view),
      };
    } else if (method == 'POST' && path == '/students/attendance/scan') {
      markStudentAttendance();
      payload = {
        'status': 'present',
        'message': 'Điểm danh mô phỏng thành công',
        'canRetry': false,
      };
    } else if (method == 'GET' && path == '/lecturers/home') {
      payload = _lecturerHome();
    } else if (method == 'GET' && path == '/lecturers/classes') {
      payload = {
        'lecturer': _lecturer,
        'summary': {
          'totalClasses': 2,
          'openSessions': openClasses.values.where((v) => v).length,
        },
        'classes': _classes,
      };
    } else if (method == 'GET' &&
        RegExp(r'^/lecturers/classes/\d+$').hasMatch(path)) {
      payload = _classDetail(int.parse(path.split('/').last));
    } else if (method == 'POST' &&
        RegExp(
          r'^/lecturers/classes/\d+/attendance-sessions$',
        ).hasMatch(path)) {
      final id = int.parse(path.split('/')[3]);
      openClasses[id] = true;
      createdClasses.add(id);
      payload = {'message': 'Đã mở phiên mô phỏng', 'session': _session(id)};
      status = 201;
    } else if (method == 'POST' &&
        RegExp(r'^/lecturers/attendance-sessions/\d+/save$').hasMatch(path)) {
      final sessionId = int.parse(path.split('/')[3]);
      final id = sessionId - 1000;
      openClasses[id] = false;
      for (final record in (body['records'] as List<dynamic>? ?? const [])) {
        if (record is Map<String, dynamic>) {
          final studentId = record['studentId'];
          final code = record['status'];
          if (studentId is int && code is String) {
            studentStatuses[studentId] = code;
          }
        }
      }
      payload = {
        'message': 'Đã lưu điểm danh mô phỏng',
        'session': _session(id),
        'summary': _classSummary,
      };
    } else if (method == 'GET' && path == '/lecturers/history') {
      payload = _history(request.url.queryParameters);
    } else if (method == 'GET' && path == '/lecturers/statistics') {
      payload = _statistics(request.url.queryParameters);
    } else if (method == 'GET' && path == '/lecturers/notifications') {
      payload = _notifications;
    } else if (method == 'PATCH' &&
        RegExp(r'^/lecturers/notifications/\d+/read$').hasMatch(path)) {
      final id = int.parse(path.split('/')[3]);
      readNotifications[id] = true;
      payload = {
        'message': 'Đã đọc thông báo mô phỏng',
        'notification': _notification(id),
      };
    } else if (method == 'GET' && path == '/lecturers/profile') {
      payload = {'lecturer': _lecturer};
    } else if (method == 'GET' && path == '/lecturers/export') {
      final csv =
          '\uFEFFMã sinh viên,Họ tên,Trạng thái\r\n9000001,Sinh viên Demo,Có mặt\r\n9000002,Nguyễn Minh Anh,Cần kiểm tra\r\n';
      return http.StreamedResponse(
        Stream.value(utf8.encode(csv)),
        200,
        request: request,
        headers: {
          'content-type': 'text/csv; charset=utf-8',
          'content-disposition': 'attachment; filename="diem-danh-demo.csv"',
        },
      );
    } else {
      payload = {'message': 'Chức năng này chưa có dữ liệu mô phỏng'};
      status = 404;
    }

    final bytes = utf8.encode(jsonEncode(payload));
    return http.StreamedResponse(
      Stream.value(bytes),
      status,
      request: request,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  String _date(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  String _schoolName() => schoolCode == 'HUST'
      ? 'Đại học Bách khoa Hà Nội'
      : 'Đại học Xây dựng Hà Nội';
  String _weekday(DateTime date) =>
      ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'][date.weekday % 7];

  Map<String, dynamic> _scheduleItem(DateTime date, int id) {
    final first = id == 11;
    final checked = first && studentCheckedIn;
    return {
      'scheduleId': id,
      'sessionId': first ? 1011 : null,
      'courseCode': first ? 'AI101' : 'NET205',
      'courseName': first ? 'Trí tuệ nhân tạo' : 'Mạng máy tính',
      'room': first ? 'A-101' : 'A-305',
      'startTime': first ? '07:30' : '13:00',
      'endTime': first ? '09:00' : '15:00',
      'lecturerName': 'Giảng viên Demo',
      'lecturerCode': lecturerCode,
      'status': checked
          ? 'checked_in'
          : first
          ? 'open'
          : 'upcoming',
      'canAttend': first && !checked,
      'dayLabel': _date(date),
      'weekdayLabel': _weekday(date),
      'occurrenceStart': DateTime(
        date.year,
        date.month,
        date.day,
        first ? 7 : 13,
        30,
      ).toIso8601String(),
      'occurrenceEnd': DateTime(
        date.year,
        date.month,
        date.day,
        first ? 9 : 15,
      ).toIso8601String(),
      'attendanceState': {
        'code': checked
            ? 'checked_in'
            : first
            ? 'open'
            : 'upcoming',
      },
      'expectedBle': {
        'beaconId': 'demo',
        'roomId': 'demo',
        'deviceIds': <String>[],
      },
    };
  }

  List<Map<String, dynamic>> _studentSchedule(DateTime date, String view) {
    final base = [
      _scheduleItem(date, 11),
      _scheduleItem(
        view == 'day' ? date : date.add(const Duration(days: 1)),
        12,
      ),
    ];
    return base;
  }

  Map<String, dynamic> _studentHome() {
    final now = DateTime.now();
    return {
      'student': {
        'id': 31,
        'mssv': studentCode,
        'fullName': 'Sinh viên Demo',
        'schoolCode': schoolCode,
        'schoolName': _schoolName(),
        'facultyName': 'Công nghệ thông tin',
        'className': '65CNTT1',
        'email': 'demo@example.invalid',
      },
      'summary': {
        'totalCourses': 2,
        'openAttendanceCount': studentCheckedIn ? 0 : 1,
        'attendedCount': studentCheckedIn ? 1 : 0,
        'unreadNotificationCount': 2,
      },
      'todaySchedules': _studentSchedule(now, 'day'),
      'notifications': [
        {
          'id': 1,
          'title': 'Đã mở điểm danh',
          'body': 'Lớp AI101 đang mở điểm danh trong bản demo.',
          'type': 'attendance_available',
          'createdAt': now.toIso8601String(),
          'isRead': false,
        },
        {
          'id': 2,
          'title': 'Lịch học tuần này',
          'body': 'Xem lịch học và thử các thao tác trên giao diện.',
          'type': 'general',
          'createdAt': now.subtract(const Duration(hours: 2)).toIso8601String(),
          'isRead': false,
        },
      ],
    };
  }

  Map<String, dynamic> get _lecturer => {
    'id': 21,
    'fullName': 'Giảng viên Demo',
    'lecturerCode': lecturerCode,
    'faculty': 'Công nghệ thông tin',
    'email': 'demo@example.invalid',
    'phoneNumber': '0900000000',
    'school': _schoolName(),
    'schoolCode': schoolCode,
  };

  Map<String, dynamic> _class(int id) {
    final first = id == 11;
    return {
      'scheduleId': id,
      'courseCode': first ? 'AI101' : 'NET205',
      'courseName': first ? 'Trí tuệ nhân tạo' : 'Mạng máy tính',
      'classCode': first ? 'AI101-01' : 'NET205-01',
      'studentCount': 3,
      'room': first ? 'A-101' : 'A-305',
      'timeLabel': first ? 'Thứ 2 • 07:30 - 09:00' : 'Thứ 5 • 13:00 - 15:00',
      'timeRange': first ? '07:30 - 09:00' : '13:00 - 15:00',
      'currentSessionStatus': _status(id),
      'totalSessions': first ? 3 : 1,
      'lastAttendanceDate': DateTime.now().toIso8601String(),
    };
  }

  List<Map<String, dynamic>> get _classes => [_class(11), _class(12)];
  Map<String, String> _status(int id) => openClasses[id] == true
      ? {'code': 'open', 'label': 'Đang mở'}
      : {
          'code': createdClasses.contains(id) ? 'closed' : 'not_created',
          'label': createdClasses.contains(id)
              ? 'Đã đóng'
              : 'Chưa tạo phiên điểm danh',
        };

  Map<String, dynamic> _session(int id) => {
    'sessionId': 1000 + id,
    'attendanceDate': DateTime.now().toIso8601String(),
    'openedAt': DateTime.now()
        .subtract(const Duration(minutes: 15))
        .toIso8601String(),
    'closesAt': DateTime.now()
        .add(const Duration(minutes: 45))
        .toIso8601String(),
    'status': _status(id),
    'summary': _classSummary,
  };

  Map<String, int> get _classSummary => {
    'totalStudents': 3,
    'okCount': studentStatuses.values.where((v) => v == 'OK').length,
    'reviewCount': studentStatuses.values.where((v) => v == 'REVIEW').length,
    'absentCount': studentStatuses.values.where((v) => v == 'ABSENT').length,
  };

  List<Map<String, dynamic>> get _students =>
      [
        {'studentId': 1, 'mssv': '9000001', 'fullName': 'Sinh viên Demo'},
        {'studentId': 2, 'mssv': '9000002', 'fullName': 'Nguyễn Minh Anh'},
        {'studentId': 3, 'mssv': '9000003', 'fullName': 'Trần Hải Nam'},
      ].map((item) {
        final status = studentStatuses[item['studentId']];
        return {
          ...item,
          'status': {
            'code': status,
            'label': switch (status) {
              'OK' => 'Có mặt',
              'REVIEW' => 'Cần kiểm tra',
              _ => 'Vắng',
            },
          },
          'recordId': item['studentId'],
          'checkInAt': status == 'OK' ? DateTime.now().toIso8601String() : null,
          'note': null,
        };
      }).toList();

  Map<String, dynamic> _classDetail(int id) => {
    'classInfo': {..._class(id), 'studentClassName': '65CNTT1'},
    'currentSession': createdClasses.contains(id) ? _session(id) : null,
    'students': _students,
    'historyPreview': [
      {
        'sessionId': 1000 + id,
        'attendanceDate': DateTime.now().toIso8601String(),
        'dayLabel': _date(DateTime.now()),
        'status': _status(id),
      },
    ],
  };

  Map<String, dynamic> _notification(int id) => {
    'id': id,
    'title': id == 1 ? 'Phiên điểm danh đã mở' : 'Tổng kết chuyên cần',
    'body': id == 1
        ? 'Lớp AI101 đang mở phiên điểm danh mô phỏng.'
        : 'Bạn có thể xem thống kê và lịch sử mẫu.',
    'type': 'attendance_available',
    'isRead': readNotifications[id] == true,
    'createdAt': DateTime.now().toIso8601String(),
  };
  Map<String, dynamic> get _notifications => {
    'unreadCount': [1, 2].where((id) => readNotifications[id] != true).length,
    'items': [_notification(1), _notification(2)],
  };

  Map<String, dynamic> _lecturerHome() => {
    'lecturer': _lecturer,
    'summary': {
      'managedClasses': 2,
      'openSessions': openClasses.values.where((v) => v).length,
      'unreadNotifications': _notifications['unreadCount'],
      'totalAttendanceHistory': 3,
    },
    'classesPreview': _classes,
    'notificationsPreview': _notifications['items'],
  };

  List<Map<String, dynamic>> get _classOptions => _classes
      .map(
        (item) => {
          'scheduleId': item['scheduleId'],
          'classCode': item['classCode'],
          'courseName': item['courseName'],
        },
      )
      .toList();

  Map<String, dynamic> _history(Map<String, String> query) {
    final id = int.tryParse(query['scheduleId'] ?? '');
    final keyword = (query['courseKeyword'] ?? '').toLowerCase();
    final items = [11, 12]
        .where(
          (classId) =>
              (id == null || id == classId) &&
              (keyword.isEmpty ||
                  _class(
                    classId,
                  )['courseName'].toString().toLowerCase().contains(keyword) ||
                  _class(
                    classId,
                  )['courseCode'].toString().toLowerCase().contains(keyword)),
        )
        .map(
          (classId) => {
            'sessionId': 1000 + classId,
            'courseName': _class(classId)['courseName'],
            'courseCode': _class(classId)['courseCode'],
            'classCode': _class(classId)['classCode'],
            'attendanceDate': DateTime.now().toIso8601String(),
            'dayLabel': _date(DateTime.now()),
            'timeRange': _class(classId)['timeRange'],
            'sessionStatus': _status(classId),
            'summary': _classSummary,
            'students': _students,
          },
        )
        .toList();
    return {
      'filters': {
        'selectedScheduleId': id,
        'selectedCourseKeyword': query['courseKeyword'],
        'selectedAttendanceDate': query['attendanceDate'],
        'classOptions': _classOptions,
      },
      'history': items,
    };
  }

  Map<String, dynamic> _statistics(Map<String, String> query) {
    final id = int.tryParse(query['scheduleId'] ?? '');
    final classes = _classes
        .where((item) => id == null || item['scheduleId'] == id)
        .map(
          (item) => {
            'scheduleId': item['scheduleId'],
            'courseCode': item['courseCode'],
            'courseName': item['courseName'],
            'classCode': item['classCode'],
            'studentCount': 3,
            'totalSessions': 2,
            'okCount': _classSummary['okCount'],
            'reviewCount': _classSummary['reviewCount'],
            'absentCount': _classSummary['absentCount'],
          },
        )
        .toList();
    return {
      'filters': {'selectedScheduleId': id, 'classOptions': _classOptions},
      'summary': {
        'totalClasses': classes.length,
        'totalSessions': classes.length * 2,
        'totalOk': classes.length * _classSummary['okCount']!,
        'totalReview': classes.length * _classSummary['reviewCount']!,
        'totalAbsent': classes.length * _classSummary['absentCount']!,
      },
      'classStatistics': classes,
      'studentStatistics': _students
          .map(
            (item) => {
              'studentId': item['studentId'],
              'mssv': item['mssv'],
              'fullName': item['fullName'],
              'className': '65CNTT1',
              'totalOk': item['status']['code'] == 'OK' ? 2 : 0,
              'totalReview': item['status']['code'] == 'REVIEW' ? 2 : 0,
              'totalAbsent': item['status']['code'] == 'ABSENT' ? 2 : 0,
            },
          )
          .toList(),
    };
  }
}

class _DemoSchoolState {
  bool studentCheckedIn = false;
  final Map<int, bool> openClasses = {11: true, 12: false};
  final Set<int> createdClasses = {11};
  final Map<int, bool> readNotifications = {};
  final Map<int, String> studentStatuses = {1: 'OK', 2: 'REVIEW', 3: 'ABSENT'};
}
