import 'package:flutter/material.dart';
import '../../core/api/portal_api.dart';
import '../../shared/models/student_home_model.dart';
import '../portal_scope.dart';

StudentController studentOf(BuildContext context, {bool watch = true}) =>
    PortalScope.of<StudentController>(context, watch: watch);

class StudentController extends PortalController {
  StudentController(super.session, super.school, super.api);
  Future<List<Json>> faceDevices() =>
      api.getList('/students/mobile-face-devices');
  Json? _profile;
  Json get profile => _profile!;
  @override
  bool get ready => _profile != null;
  List<Json> history = [], requests = [];
  Future<void> submitLeave(
    int id,
    String date,
    String reason,
    String? arrival,
  ) async {
    await api.post('/students/leave-requests', {
      'scheduleId': id,
      'date': date,
      'reason': reason,
      'kind': arrival == null ? 'leave' : 'late',
      'arrival': ?arrival,
    });
    await refresh();
  }

  List<StudentScheduleItemModel> today = [];
  final _months = <String, List<StudentScheduleItemModel>>{};
  final _pending = <String, Future<void>>{};
  int? selectedSessionId;
  static String monthKey(DateTime d) => dayKey(d).substring(0, 7);
  List<StudentScheduleItemModel> onDate(DateTime day) =>
      (_months[monthKey(day)] ?? const <StudentScheduleItemModel>[])
          .where((e) => e.dayLabel == dayKey(day))
          .toList();
  List<StudentScheduleItemModel> get open =>
      today.where((e) => e.canAttend && e.sessionId != null).toList();
  StudentScheduleItemModel? get active => selectedSessionId == null
      ? open.firstOrNull
      : open.where((e) => e.sessionId == selectedSessionId).firstOrNull;
  List<StudentScheduleItemModel> get upcoming =>
      (_months[monthKey(schoolNow())] ?? const <StudentScheduleItemModel>[])
          .where((e) => e.occurrenceStart?.isAfter(DateTime.now()) ?? false)
          .toList();
  int get present => history
      .where((e) => ['present', 'late'].contains(e['status']['code']))
      .length;
  String get rate => history.isEmpty
      ? '—'
      : '${(100 * present / history.length).toStringAsFixed(1)}%';

  Future<Json> _monthResponse(DateTime date) =>
      api.get('/students/schedule', {'date': dayKey(date), 'view': 'month'});
  List<StudentScheduleItemModel> _parseMonth(Json response) =>
      rows(response['items']).map(StudentScheduleItemModel.fromJson).toList();

  Future<void> ensureMonth(DateTime date, {bool force = false}) {
    final key = monthKey(date);
    if (!force && _months.containsKey(key)) return Future.value();
    return _pending.putIfAbsent(
      key,
      () => _monthResponse(date)
          .then(_parseMonth)
          .then((list) {
            if (disposed) return;
            _months[key] = list;
            if (key == monthKey(schoolNow())) today = onDate(schoolNow());
            changed();
          })
          .whenComplete(() => _pending.remove(key)),
    );
  }

  @override
  Map<String, Future<void> Function()> sections(
    void Function(VoidCallback) apply,
  ) => {
    'thông báo': () async {
      final result = rows((await api.get('/students/notifications'))['items']);
      apply(() => notifications = result);
    },
    'đơn xin phép': () async {
      final result = rows((await api.get('/students/leave-requests'))['items']);
      apply(() => requests = result);
    },
    'lịch sử': () async {
      final result = rows(
        (await api.get('/students/attendance-history'))['items'],
      );
      apply(() => history = result);
    },
  };

  @override
  Future<VoidCallback> load() async {
    final now = schoolNow();
    final [p, month] = await Future.wait([
      api.get('/students/profile'),
      _monthResponse(now),
    ]);
    final m = _parseMonth(month);
    final profile = p['student'] as Json;
    return () {
      _profile = profile;
      _months[monthKey(now)] = m;
      today = onDate(now);
    };
  }

  Future<void> markRead(String id) async {
    await api.post('/students/notifications/$id/read');
    for (final n in notifications) {
      if (n['id'].toString() == id) n['isRead'] = true;
    }
    changed();
  }
}
