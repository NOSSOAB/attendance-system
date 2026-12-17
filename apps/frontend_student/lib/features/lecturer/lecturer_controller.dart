import 'package:flutter/material.dart';
import '../../core/api/portal_api.dart';
import '../../core/api/lecturer_api_service.dart';
import '../portal_scope.dart';

LecturerController lecturerOf(BuildContext context, {bool watch = true}) =>
    PortalScope.of<LecturerController>(context, watch: watch);

class LecturerController extends PortalController {
  LecturerController(super.session, super.school, super.api);
  late final _service = LecturerApiService(
    accessToken: session.accessToken,
    client: api.client,
  );
  Json? _profile;
  Json get profile => _profile!;
  static double percentage(Json c) {
    final sum = c['okCount'] + c['reviewCount'] + c['absentCount'];
    return sum == 0 ? 0.0 : c['okCount'] * 100.0 / sum;
  }

  List<Json> requests = [];
  @override
  int get unread =>
      super.unread + requests.where((r) => r['status'] == 'pending').length;
  Future<void> decide(String id, bool approve) => _commit(
    () => api.post('/lecturers/leave-requests/$id/decision', {
      'approve': approve,
    }),
  );
  @override
  bool get ready => _profile != null;
  List<Json> classes = [], calendar = [], classStats = [], studentStats = [];
  // Homeroom names differ from course codes. Filter by the backend's actual
  // class membership, then aggregate once per student across selected classes.
  Iterable<Json> risks(String term, String course) sync* {
    if (term == 'Tất cả' && course == 'Tất cả') {
      yield* studentStats;
      return;
    }
    final totals = <int, Json>{};
    for (final c in classStats) {
      if (term != 'Tất cả' && c['term'] != term) continue;
      if (course != 'Tất cả' && c['classCode'] != course) continue;
      for (final entry in rows(c['risks'] ?? const [])) {
        final risk = totals.putIfAbsent(
          entry['studentId'],
          () => {'totalAbsent': 0, 'totalReview': 0},
        );
        risk['totalAbsent'] += entry['totalAbsent'];
        risk['totalReview'] += entry['totalReview'];
      }
    }
    for (final student in studentStats) {
      final risk = totals[student['studentId']];
      if (risk != null) yield {...student, ...risk};
    }
  }

  Json? detail;
  int? selected;
  bool busy = false;
  int _calendarId = 0;
  int _detailId = 0;
  DateTime anchor = schoolNow();
  Json? get current => detail?['currentSession'];
  bool get isOpen => current?['status']['code'] == 'open';
  List<Json> get students => detail == null ? [] : rows(detail!['students']);
  Json? get selectedClass =>
      classes.where((c) => c['scheduleId'] == selected).firstOrNull;
  int get present => students.where((s) => s['status']['code'] == 'OK').length;
  String get rate {
    final total = classStats.fold<int>(
      0,
      (v, c) => v + (c['okCount'] + c['absentCount'] + c['reviewCount'] as int),
    );
    final ok = classStats.fold<int>(0, (v, c) => v + (c['okCount'] as int));
    return total == 0 ? '—' : '${(ok * 100 / total).toStringAsFixed(1)}%';
  }

  Future<Json> _calendar(DateTime date) =>
      api.get('/lecturers/calendar', {'date': dayKey(date)});
  Future<void> loadCalendar(DateTime date) async {
    anchor = date;
    final id = ++_calendarId;
    final result = await _calendar(date);
    if (id == _calendarId) {
      calendar = rows(result['items']);
      changed();
    }
  }

  @override
  Map<String, Future<void> Function()> sections(
    void Function(VoidCallback) apply,
  ) => {
    'thông báo': () async {
      final result = rows((await api.get('/lecturers/notifications'))['items']);
      apply(() => notifications = result);
    },
    'đơn xin phép': () async {
      final result = rows(
        (await api.get('/lecturers/leave-requests'))['items'],
      );
      apply(() => requests = result);
    },
    'thống kê': () async {
      final stats = await api.get('/lecturers/statistics');
      final classes = rows(stats['classStatistics']);
      final students = rows(stats['studentStatistics']);
      apply(() {
        classStats = classes;
        studentStats = students;
      });
    },
  };

  @override
  Future<VoidCallback> load() async {
    final calendarId = ++_calendarId;
    final detailId = ++_detailId;
    final [c, d] = await Future.wait([
      api.get('/lecturers/classes'),
      _calendar(anchor),
    ]);
    final list = rows(c['classes']);
    final days = rows(d['items']);
    final today = days
        .where((e) => e['date'] == dayKey(schoolNow()))
        .map((e) => e['scheduleId'])
        .toSet();
    final id =
        (list.where((e) => e['scheduleId'] == selected).firstOrNull ??
                list
                    .where((e) => e['currentSessionStatus']['code'] == 'open')
                    .firstOrNull ??
                list
                    .where((e) => today.contains(e['scheduleId']))
                    .firstOrNull ??
                list.firstOrNull)?['scheduleId']
            as int?;
    final data = id == null ? null : await api.get('/lecturers/classes/$id');
    return () {
      classes = list;
      _profile = c['lecturer'];
      if (calendarId == _calendarId) calendar = days;
      if (detailId == _detailId) {
        selected = id;
        detail = data;
      }
    };
  }

  Future<void> select(int id) async {
    if (busy) return;
    final version = ++_detailId;
    selected = id;
    detail = null;
    changed();
    await _read(id, version);
  }

  Future<void> _read(int id, int version) async {
    try {
      final result = await api.get('/lecturers/classes/$id');
      if (!disposed && version == _detailId) {
        detail = result;
        error = null;
        changed();
      }
    } catch (e) {
      if (version == _detailId) {
        error = displayError(e);
        changed();
      }
    }
  }

  Future<void> poll() async {
    if (!busy && !loading && selected != null) {
      await _read(selected!, ++_detailId);
    }
  }

  Future<void> _commit(Future<Json> Function() change) async {
    if (busy || loading) throw Exception('Đang đồng bộ dữ liệu');
    busy = true;
    _detailId++;
    changed();
    try {
      await change();
    } finally {
      if (!disposed) {
        await refresh();
        busy = false;
        changed();
      }
    }
  }

  Future<void> open(int scheduleId) {
    if (scheduleId != selected || isOpen) {
      throw Exception('Vui lòng tải lại lớp');
    }
    return _commit(
      () => _service.createAttendanceSession(
        schoolCode: school.code,
        lecturerCode: session.user.code,
        scheduleId: scheduleId,
        startAt: DateTime.now(),
        durationMinutes: 15,
      ),
    );
  }

  Future<void> close(int sessionId) {
    if (!isOpen || sessionId != current?['sessionId']) {
      throw Exception('Phiên đã thay đổi');
    }
    return _commit(
      () => _service.saveAttendanceSession(
        schoolCode: school.code,
        lecturerCode: session.user.code,
        sessionId: sessionId,
        records: [],
      ),
    );
  }

  Future<void> makeup(int sessionId, Json student, String note) {
    if (!isOpen || sessionId != current?['sessionId']) {
      throw Exception('Phiên đã thay đổi');
    }
    return _commit(
      () => api.post('/lecturers/attendance-sessions/$sessionId/save', {
        'keepOpen': true,
        'records': [
          {
            'studentId': student['studentId'],
            'recordId': ?student['recordId'],
            'expectedUpdatedAt': student['updatedAt'],
            'note': note,
            'status': 'OK',
          },
        ],
      }),
    );
  }

  Future<void> markRead(String id) async {
    await _service.markNotificationAsRead(
      schoolCode: school.code,
      lecturerCode: session.user.code,
      notificationId: int.parse(id),
    );
    for (final n in notifications) {
      if (n['id'].toString() == id) n['isRead'] = true;
    }
    changed();
  }
}
