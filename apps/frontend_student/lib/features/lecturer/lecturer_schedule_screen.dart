import 'lecturer_controller.dart';
import '../portal_scope.dart';
import 'package:flutter/material.dart';
import 'lecturer_home_screen.dart';

class LecturerLeaveRequestItem {
  final String id;
  final String studentName;
  final String studentCode;
  final String classCode;
  final String courseName;
  final String sessionLabel;
  final String requestType; // 'Xin nghỉ' | 'Xin tới muộn'
  final String lateTime;
  final String reason;
  String status; // 'Chờ duyệt' | 'Đã duyệt' | 'Từ chối'

  LecturerLeaveRequestItem({
    required this.id,
    required this.studentName,
    required this.studentCode,
    required this.classCode,
    required this.courseName,
    required this.sessionLabel,
    required this.requestType,
    this.lateTime = '',
    required this.reason,
    this.status = 'Chờ duyệt',
  });
}

class LecturerScheduleEvent {
  final String id;
  final String dateKey;
  int get dayOfMonth => DateTime.parse(dateKey).day;
  final String periodBadge;
  final String statusBadge;
  final bool isOpen;
  final String courseTitle;
  final String classCode;
  final String timeRange;
  final String room;
  final String attendanceSummary;
  final String sessionProgress;
  final String eventType; // 'Lịch học' | 'Lịch thi'

  const LecturerScheduleEvent({
    required this.id,
    required this.dateKey,
    required this.periodBadge,
    required this.statusBadge,
    required this.isOpen,
    required this.courseTitle,
    required this.classCode,
    required this.timeRange,
    required this.room,
    required this.attendanceSummary,
    required this.sessionProgress,
    this.eventType = 'Lịch học',
  });
}

class LecturerScheduleScreen extends StatefulWidget {
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenNotifications;

  const LecturerScheduleScreen({
    super.key,
    this.onOpenHome,
    this.onOpenAttendance,
    this.onOpenProfile,
    this.onOpenNotifications,
  });

  @override
  State<LecturerScheduleScreen> createState() => _LecturerScheduleScreenState();
}

class _LecturerScheduleScreenState extends State<LecturerScheduleScreen> {
  int _viewMode = 0; // 0: Ngày, 1: Tuần, 2: Tháng
  LecturerController get store => lecturerOf(context, watch: false);
  late DateTime _date = DateTime.parse(dayKey(store.anchor));
  int get _selectedDay => _date.day;
  List<DateTime> get _weekDays =>
      List.generate(7, (i) => _date.add(Duration(days: 1 - _date.weekday + i)));
  final _weekLabels = const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  final _monthWeekdays = const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  Future<void> _move(DateTime d) async {
    setState(() => _date = d);
    try {
      await store.loadCalendar(d);
    } catch (e) {
      if (mounted) showMessage(context, displayError(e));
    }
  }

  List<LecturerScheduleEvent> get _events {
    final classes = {for (final c in store.classes) c['scheduleId']: c};
    final result = <LecturerScheduleEvent>[];
    for (final event in store.calendar) {
      final c = classes[event['scheduleId']];
      if (c == null) continue;
      final today = event['date'] == dayKey(schoolNow());
      result.add(
        LecturerScheduleEvent(
          id: '${c['scheduleId']}',
          dateKey: event['date'],
          periodBadge: event['date'],
          statusBadge: today ? c['currentSessionStatus']['label'] : 'Lịch dạy',
          isOpen: today,
          courseTitle: c['courseName'],
          classCode: c['classCode'],
          timeRange: c['timeRange'],
          room: c['room'],
          attendanceSummary: '${c['studentCount']} SV',
          sessionProgress: '${c['totalSessions']} phiên',
        ),
      );
    }
    return result;
  }

  List<LecturerLeaveRequestItem> get _leaveRequests => [
    for (final r in store.requests)
      LecturerLeaveRequestItem(
        id: '${r['id']}',
        studentName: r['studentName'],
        studentCode: r['mssv'],
        classCode: r['classCode'],
        courseName: r['courseName'],
        sessionLabel: r['date'],
        requestType: r['kind'] == 'late' ? 'Xin tới muộn' : 'Xin nghỉ',
        lateTime: r['arrival'] ?? '',
        reason: r['reason'],
        status: r['label'],
      ),
  ];
  Future<void> _decide(String id, bool approve) async {
    try {
      await store.decide(id, approve);
    } catch (e) {
      if (mounted) showMessage(context, displayError(e));
    }
  }

  int get _pendingLeaveCount =>
      _leaveRequests.where((r) => r.status == 'Chờ duyệt').length;

  String get _selectedDateHeading =>
      '${_weekLabels[_date.weekday - 1]}, ${dayKey(_date)}';
  void _openLeaveRequestsSheet({String? classFilter}) {
    String activeTab = 'Chờ duyệt';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LecturerHomeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final tabs = ['Chờ duyệt', 'Đã duyệt', 'Từ chối', 'Tất cả'];
          final visibleItems = _leaveRequests.where((item) {
            final matchesClass =
                classFilter == null || item.classCode == classFilter;
            final matchesStatus =
                activeTab == 'Tất cả' || item.status == activeTab;
            return matchesClass && matchesStatus;
          }).toList();

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: LecturerHomeColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        classFilter == null
                            ? 'Đơn xin nghỉ / xin tới muộn'
                            : 'Đơn của lớp $classFilter',
                        style: const TextStyle(
                          fontFamily: 'BeVietnamPro',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: LecturerHomeColors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: LecturerHomeColors.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$_pendingLeaveCount chờ duyệt',
                          style: const TextStyle(
                            fontFamily: 'BeVietnamPro',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: LecturerHomeColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: tabs.map((t) {
                        final selected = activeTab == t;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setSheetState(() => activeTab = t),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? LecturerHomeColors.primary
                                    : LecturerHomeColors.background,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: selected
                                      ? LecturerHomeColors.primary
                                      : LecturerHomeColors.border,
                                ),
                              ),
                              child: Text(
                                t,
                                style: TextStyle(
                                  fontFamily: 'BeVietnamPro',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : LecturerHomeColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (visibleItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: LecturerHomeColors.background,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Không có đơn nào trong mục này.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'BeVietnamPro',
                          fontSize: 12.5,
                          color: LecturerHomeColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 340),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: visibleItems.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) {
                          final req = visibleItems[idx];
                          final isLate = req.requestType == 'Xin tới muộn';
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: LecturerHomeColors.background,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: LecturerHomeColors.border,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${req.studentName} (${req.studentCode})',
                                        style: const TextStyle(
                                          fontFamily: 'BeVietnamPro',
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: LecturerHomeColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isLate
                                            ? LecturerHomeColors.warningBg
                                            : LecturerHomeColors.primarySoft,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        isLate
                                            ? '${req.requestType} (${req.lateTime})'
                                            : req.requestType,
                                        style: TextStyle(
                                          fontFamily: 'BeVietnamPro',
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: isLate
                                              ? LecturerHomeColors.warningText
                                              : LecturerHomeColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Lớp ${req.classCode} • ${req.courseName}',
                                  style: const TextStyle(
                                    fontFamily: 'BeVietnamPro',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: LecturerHomeColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  req.sessionLabel,
                                  style: const TextStyle(
                                    fontFamily: 'BeVietnamPro',
                                    fontSize: 11,
                                    color: LecturerHomeColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Lý do: ${req.reason}',
                                  style: const TextStyle(
                                    fontFamily: 'BeVietnamPro',
                                    fontSize: 12,
                                    color: LecturerHomeColors.textPrimary,
                                  ),
                                ),
                                if (req.status == 'Chờ duyệt') ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                LecturerHomeColors.dangerText,
                                            side: const BorderSide(
                                              color:
                                                  LecturerHomeColors.dangerBg,
                                            ),
                                            backgroundColor:
                                                LecturerHomeColors.dangerBg,
                                          ),
                                          onPressed: () {
                                            _decide(req.id, false);
                                            Navigator.of(context).pop();
                                          },
                                          child: const Text('Từ chối'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                LecturerHomeColors.primary,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                          ),
                                          onPressed: () {
                                            _decide(req.id, true);
                                            Navigator.of(context).pop();
                                          },
                                          child: const Text('Duyệt đơn'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Trạng thái: ${req.status}',
                                    style: TextStyle(
                                      fontFamily: 'BeVietnamPro',
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: req.status == 'Đã duyệt'
                                          ? LecturerHomeColors.successText
                                          : LecturerHomeColors.dangerText,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openAttendanceForEvent(LecturerScheduleEvent event) {
    store.select(int.parse(event.id));
    if (widget.onOpenAttendance != null) {
      widget.onOpenAttendance!.call();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Mở điểm danh ca dạy ${event.courseTitle} (${event.classCode}).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    lecturerOf(context);
    final dayEvents = _events
        .where(
          (e) => switch (_viewMode) {
            0 => e.dateKey == dayKey(_date),
            1 => _weekDays.any((d) => dayKey(d) == e.dateKey),
            _ => e.dateKey.substring(0, 7) == dayKey(_date).substring(0, 7),
          },
        )
        .toList();

    return Scaffold(
      backgroundColor: LecturerHomeColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            color: LecturerHomeColors.background,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        Transform.translate(
                          offset: const Offset(0, -16),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildCalendarCard(),
                                const SizedBox(height: 12),
                                _buildLeaveShortcutCard(),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _viewMode == 0
                                          ? 'Chi tiết ngày ${dayKey(_date)}'
                                          : 'Danh sách ca dạy & lịch thi',
                                      style: const TextStyle(
                                        fontFamily: 'BeVietnamPro',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: LecturerHomeColors.textPrimary,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: LecturerHomeColors.primarySoft,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '${dayEvents.length} sự kiện',
                                        style: const TextStyle(
                                          fontFamily: 'BeVietnamPro',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: LecturerHomeColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (dayEvents.isEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: LecturerHomeColors.surface,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: LecturerHomeColors.border,
                                      ),
                                    ),
                                    child: const Text(
                                      'Không có ca dạy hoặc lịch coi thi nào trong ngày đã chọn.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'BeVietnamPro',
                                        fontSize: 12.5,
                                        color: LecturerHomeColors.textSecondary,
                                      ),
                                    ),
                                  )
                                else
                                  ...dayEvents.map(_buildEventCard),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildBottomNav(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 30),
      decoration: const BoxDecoration(
        color: LecturerHomeColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lịch dạy & Coi thi',
                  style: TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  store.profile['school'] ?? store.school.name,
                  style: TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: LecturerHomeColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            onPressed: () => _move(DateTime.parse(dayKey(schoolNow()))),
            child: const Text(
              'Hôm nay',
              style: TextStyle(
                fontFamily: 'BeVietnamPro',
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (widget.onOpenNotifications != null) ...[
            const SizedBox(width: 6),
            Material(
              color: Colors.white.withValues(alpha: 0.16),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.onOpenNotifications,
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCalendarCard() {
    final modes = ['Ngày', 'Tuần', 'Tháng'];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: LecturerHomeColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: List.generate(modes.length, (i) {
                final selected = _viewMode == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _viewMode = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: selected
                            ? LecturerHomeColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        modes[i],
                        style: TextStyle(
                          fontFamily: 'BeVietnamPro',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : LecturerHomeColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
          if (_viewMode == 2)
            _buildMonthGrid()
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => _move(
                    _date.subtract(Duration(days: _viewMode == 1 ? 7 : 1)),
                  ),
                  icon: const Icon(Icons.chevron_left_rounded, size: 20),
                ),
                Text(
                  _viewMode == 1
                      ? '${dayKey(_weekDays.first)} – ${dayKey(_weekDays.last)}'
                      : _selectedDateHeading,
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      _move(_date.add(Duration(days: _viewMode == 1 ? 7 : 1))),
                  icon: const Icon(Icons.chevron_right_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: List.generate(_weekDays.length, (i) {
                final d = _weekDays[i];
                final active = dayKey(_date) == dayKey(d);
                final hasEvent = _events.any((e) => e.dateKey == dayKey(d));
                return Expanded(
                  child: GestureDetector(
                    onTap: () => _move(d),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: active
                            ? LecturerHomeColors.primary
                            : LecturerHomeColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _weekLabels[i],
                            style: TextStyle(
                              fontFamily: 'BeVietnamPro',
                              fontSize: 10.5,
                              color: active
                                  ? Colors.white70
                                  : LecturerHomeColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${d.day}',
                            style: TextStyle(
                              fontFamily: 'BeVietnamPro',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: active
                                  ? Colors.white
                                  : LecturerHomeColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: hasEvent
                                  ? (active
                                        ? Colors.white
                                        : LecturerHomeColors.successText)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthGrid() {
    final leadingBlanks = DateTime(_date.year, _date.month, 1).weekday - 1;
    final daysInMonth = DateTime(_date.year, _date.month + 1, 0).day;
    final cells = <int?>[
      for (int i = 0; i < leadingBlanks; i++) null,
      for (int d = 1; d <= daysInMonth; d++) d,
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tháng ${_date.month} / ${_date.year}',
              style: TextStyle(
                fontFamily: 'BeVietnamPro',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: LecturerHomeColors.textPrimary,
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () =>
                      _move(DateTime(_date.year, _date.month - 1, 1)),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () =>
                      _move(DateTime(_date.year, _date.month + 1, 1)),
                ),
              ],
            ),
            const Text(
              '',
              style: TextStyle(
                fontFamily: 'BeVietnamPro',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: LecturerHomeColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: _monthWeekdays
              .map(
                (label) => Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontFamily: 'BeVietnamPro',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: LecturerHomeColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        Column(
          children: List.generate(cells.length ~/ 7, (rowIdx) {
            final rowCells = cells.sublist(rowIdx * 7, rowIdx * 7 + 7);
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: rowCells.map((day) {
                  if (day == null) {
                    return const Expanded(child: SizedBox(height: 38));
                  }
                  final active = _selectedDay == day;
                  final dayEventList = _events
                      .where(
                        (e) =>
                            e.dateKey ==
                            dayKey(DateTime(_date.year, _date.month, day)),
                      )
                      .toList();
                  final hasExam = dayEventList.any(
                    (e) => e.eventType == 'Lịch thi',
                  );
                  final hasClass = dayEventList.isNotEmpty;

                  Color dotColor = Colors.transparent;
                  if (hasExam) {
                    dotColor = active
                        ? Colors.white
                        : LecturerHomeColors.warningText;
                  } else if (hasClass) {
                    dotColor = active
                        ? Colors.white
                        : LecturerHomeColors.successText;
                  }

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _date = DateTime(_date.year, _date.month, day);
                        _viewMode = 0;
                      }),
                      child: Container(
                        height: 38,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: active
                              ? LecturerHomeColors.primary
                              : LecturerHomeColors.background,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$day',
                              style: TextStyle(
                                fontFamily: 'BeVietnamPro',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: active
                                    ? Colors.white
                                    : LecturerHomeColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: dotColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildLeaveShortcutCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _openLeaveRequestsSheet(),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LecturerHomeColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LecturerHomeColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: LecturerHomeColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.assignment_late_outlined,
                color: LecturerHomeColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Xem đơn xin nghỉ / xin tới muộn',
                    style: TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: LecturerHomeColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$_pendingLeaveCount đơn chờ duyệt theo lớp học phần',
                    style: const TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 11.5,
                      color: LecturerHomeColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: LecturerHomeColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(LecturerScheduleEvent event) {
    final classLeaveCount = _leaveRequests
        .where((r) => r.classCode == event.classCode && r.status == 'Chờ duyệt')
        .length;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: LecturerHomeColors.background,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  event.periodBadge,
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: event.isOpen
                      ? LecturerHomeColors.successBg
                      : LecturerHomeColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  event.statusBadge,
                  style: TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: event.isOpen
                        ? LecturerHomeColors.successText
                        : LecturerHomeColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${event.courseTitle} (${event.classCode})',
            style: const TextStyle(
              fontFamily: 'BeVietnamPro',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: LecturerHomeColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetaBox(
                  icon: Icons.access_time_rounded,
                  label: 'Thời gian',
                  value: event.timeRange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetaBox(
                  icon: Icons.location_on_outlined,
                  label: 'Phòng học',
                  value: event.room,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                event.attendanceSummary,
                style: const TextStyle(
                  fontFamily: 'BeVietnamPro',
                  fontSize: 12,
                  color: LecturerHomeColors.textSecondary,
                ),
              ),
              Text(
                event.sessionProgress,
                style: const TextStyle(
                  fontFamily: 'BeVietnamPro',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: LecturerHomeColors.primary,
                ),
              ),
            ],
          ),
          if (classLeaveCount > 0) ...[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () =>
                  _openLeaveRequestsSheet(classFilter: event.classCode),
              child: Text(
                'Có $classLeaveCount đơn xin nghỉ / tới muộn chờ duyệt của lớp ${event.classCode}',
                style: const TextStyle(
                  fontFamily: 'BeVietnamPro',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: LecturerHomeColors.warningText,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (event.isOpen)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                backgroundColor: LecturerHomeColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => _openAttendanceForEvent(event),
              child: const Text(
                'Mở điểm danh ca dạy',
                style: TextStyle(
                  fontFamily: 'BeVietnamPro',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: LecturerHomeColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: LecturerHomeColors.border),
              ),
              alignment: Alignment.center,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: LecturerHomeColors.textSecondary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Chưa đến giờ ca dạy',
                    style: TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: LecturerHomeColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetaBox({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: LecturerHomeColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: LecturerHomeColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 10.5,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    const currentTab = 1;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, 'Trang chủ'),
      (Icons.calendar_today_outlined, Icons.calendar_today_rounded, 'Lịch'),
      (
        Icons.qr_code_scanner_outlined,
        Icons.qr_code_scanner_rounded,
        'Điểm danh',
      ),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Hồ sơ'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: LecturerHomeColors.surface,
        border: Border(top: BorderSide(color: LecturerHomeColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (index) {
              final active = currentTab == index;
              final item = items[index];
              final color = active
                  ? LecturerHomeColors.primary
                  : LecturerHomeColors.textSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (index == 0) widget.onOpenHome?.call();
                    if (index == 2) widget.onOpenAttendance?.call();
                    if (index == 3) widget.onOpenProfile?.call();
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(active ? item.$2 : item.$1, size: 22, color: color),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontFamily: 'BeVietnamPro',
                          fontSize: 11,
                          color: color,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
