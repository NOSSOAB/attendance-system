import 'package:flutter/material.dart';
import 'sa_periods.dart';
import 'sa_theme.dart';
import 'student_leave_request_screen.dart';

enum ScheduleViewMode { day, week, month }

enum ScheduleEntryKind { classSession, exam, onlineClass, suspended }

class ScheduleEntryData {
  final String id;
  final ScheduleEntryKind kind;
  final String? slotBanner;
  final String title;
  final String subtitle;
  final String statusText;
  final Color statusBg;
  final Color statusColor;
  final List<(String label, String value, bool highlightValue)> details;
  final bool showAttendanceBanner;
  final bool attendanceOpen;
  final String? attendanceSubtitle;
  final bool showLeaveLink;
  final LeaveClassOption? leaveClassOption;

  const ScheduleEntryData({
    required this.id,
    required this.kind,
    this.slotBanner,
    required this.title,
    required this.subtitle,
    required this.statusText,
    required this.statusBg,
    required this.statusColor,
    required this.details,
    this.showAttendanceBanner = false,
    this.attendanceOpen = false,
    this.attendanceSubtitle,
    this.showLeaveLink = false,
    this.leaveClassOption,
  });
}

class StudentScheduleScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenProfile;

  const StudentScheduleScreen({
    super.key,
    this.onBackToHome,
    this.onOpenAttendance,
    this.onOpenProfile,
  });

  @override
  State<StudentScheduleScreen> createState() => _StudentScheduleScreenState();
}

class _StudentScheduleScreenState extends State<StudentScheduleScreen> {
  ScheduleViewMode _viewMode = ScheduleViewMode.week;
  DateTime _selectedDate = DateTime(2026, 4, 24);
  DateTime _focusedMonth = DateTime(2026, 4, 1);
  String _selectedSemester = 'Học kỳ 2';
  bool _isSyncing = false;

  static const List<String> _weekdayShort = [
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
    'T7',
    'CN',
  ];

  static const List<String> _weekdayFull = [
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];

  static const List<String> _dayStripShort = [
    'Th 2',
    'Th 3',
    'Th 4',
    'Th 5',
    'Th 6',
    'Th 7',
    'CN',
  ];

  String _formatDateKey(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String _formatDdMm(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  String _formatFullVietnameseDate(DateTime d) {
    final wd = _weekdayFull[d.weekday - 1];
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$wd, $day/$month/${d.year}';
  }

  String _formatHeaderDateBadge(DateTime d) {
    final wd = _dayStripShort[d.weekday - 1];
    return '$wd, ${_formatDdMm(d)}';
  }

  DateTime _mondayOf(DateTime d) {
    final clean = DateTime(d.year, d.month, d.day);
    return clean.subtract(Duration(days: clean.weekday - DateTime.monday));
  }

  int _weekNumberOf(DateTime d) {
    final monday = _mondayOf(d);
    final baseWeek32Monday = DateTime(2026, 4, 20);
    final diffWeeks = monday.difference(baseWeek32Monday).inDays ~/ 7;
    return 32 + diffWeeks;
  }

  List<ScheduleEntryData> _entriesForDate(DateTime d) {
    final key = _formatDateKey(d);
    final period1to3 = SaClassScheduleConfig.formatPeriodRange(1, 3);
    final p1Start = SaClassScheduleConfig.ofPeriod(1).startText;
    final p3End = SaClassScheduleConfig.ofPeriod(3).endText;
    final p7Start = SaClassScheduleConfig.ofPeriod(7).startText;
    final p9End = SaClassScheduleConfig.ofPeriod(9).endText;

    if (key == '2026-04-24') {
      return [
        ScheduleEntryData(
          id: '24_1',
          kind: ScheduleEntryKind.classSession,
          slotBanner: 'Ca 1 • Tiết 1 - 3',
          title: 'Cấu trúc dữ liệu và giải thuật 2',
          subtitle: 'Mã HP: IT204 • 3 Tín chỉ',
          statusText: 'ĐANG DIỄN RA',
          statusBg: SaColors.successBg,
          statusColor: SaColors.successText,
          details: [
            ('Tiết:', '1 - 3', false),
            ('Giờ:', '$p1Start - $p3End', false),
            ('Phòng:', 'P.MAY 4 - H1', false),
            ('Giảng viên:', 'TS. Nguyễn Minh Hải', false),
          ],
          showAttendanceBanner: true,
          attendanceOpen: true,
          attendanceSubtitle: 'Giảng viên đang mở điểm danh',
          showLeaveLink: true,
          leaveClassOption: const LeaveClassOption(
            id: 'it204_2',
            courseCode: 'IT204',
            courseName: 'Cấu trúc dữ liệu và giải thuật 2',
            classGroup: '65CNTT2 • Nhóm 01',
            startPeriod: 1,
            endPeriod: 3,
            room: 'P.MAY 4 - H1',
            lecturer: 'TS. Nguyễn Minh Hải',
          ),
        ),
        ScheduleEntryData(
          id: '24_2',
          kind: ScheduleEntryKind.classSession,
          slotBanner: 'Ca 2 • Tiết 7 - 9',
          title: 'Kết cấu Bê tông Cốt thép 1',
          subtitle: 'Mã HP: XD201 • 3 Tín chỉ',
          statusText: 'SẮP DIỄN RA',
          statusBg: SaColors.primarySoft,
          statusColor: SaColors.primary,
          details: [
            ('Tiết:', '7 - 9', false),
            ('Giờ:', '$p7Start - $p9End', false),
            ('Phòng:', '302-H1', false),
            ('Giảng viên:', 'TS. Trần Văn Nam', false),
          ],
          showAttendanceBanner: true,
          attendanceOpen: false,
          attendanceSubtitle: 'Giảng viên đã tắt điểm danh',
          showLeaveLink: true,
          leaveClassOption: const LeaveClassOption(
            id: 'xd201_1',
            courseCode: 'XD201',
            courseName: 'Kết cấu Bê tông Cốt thép 1',
            classGroup: '65KD1 • Nhóm 02',
            startPeriod: 7,
            endPeriod: 9,
            room: '302-H1',
            lecturer: 'TS. Trần Văn Nam',
          ),
        ),
        const ScheduleEntryData(
          id: '24_3',
          kind: ScheduleEntryKind.exam,
          slotBanner: 'Ca 3 • Ca thi 4',
          title: 'Cơ học Đất & Nền móng',
          subtitle: 'Mã HP: XD105 • 3 Tín chỉ',
          statusText: 'LỊCH THI CK',
          statusBg: SaColors.warningBg,
          statusColor: SaColors.warningText,
          details: [
            ('Ca thi:', 'Ca 4', false),
            ('Thời gian:', '16:00 - 17:30', false),
            ('Phòng:', 'GD 204-A1', false),
            ('Số báo danh:', 'SBD 18', true),
            ('Hình thức:', 'Tự luận 60 phút', false),
          ],
        ),
      ];
    }

    if (key == '2026-04-25') {
      return [
        ScheduleEntryData(
          id: '25_1',
          kind: ScheduleEntryKind.classSession,
          slotBanner: 'Ca 1 • Tiết 1 - 3',
          title: 'Tin học ứng dụng trong XD',
          subtitle: 'Mã HP: TH210 • 2 Tín chỉ ($period1to3)',
          statusText: 'SẮP TỚI',
          statusBg: SaColors.primarySoft,
          statusColor: SaColors.primary,
          details: [
            ('Tiết:', '1 - 3', false),
            ('Giờ:', '$p1Start - $p3End', false),
            ('Phòng:', 'P.MAY 2 - H1', false),
            ('Giảng viên:', 'ThS. Vũ Hoàng Long', false),
          ],
          showLeaveLink: true,
          leaveClassOption: const LeaveClassOption(
            id: 'th210_1',
            courseCode: 'TH210',
            courseName: 'Tin học ứng dụng trong XD',
            classGroup: '65KD1 • Nhóm 03',
            startPeriod: 1,
            endPeriod: 3,
            room: 'P.MAY 2 - H1',
            lecturer: 'ThS. Vũ Hoàng Long',
          ),
        ),
      ];
    }

    if (d.weekday == DateTime.sunday) {
      return const [];
    }

    return [
      ScheduleEntryData(
        id: '${key}_default',
        kind: ScheduleEntryKind.classSession,
        slotBanner: 'Ca 1 • Tiết 1 - 3',
        title: 'Kết cấu Bê tông Cốt thép 1',
        subtitle: 'Mã HP: XD201 • 3 Tín chỉ',
        statusText: 'SẮP DIỄN RA',
        statusBg: SaColors.primarySoft,
        statusColor: SaColors.primary,
        details: [
          ('Tiết:', '1 - 3', false),
          ('Giờ:', '$p1Start - $p3End', false),
          ('Phòng:', '302-H1', false),
          ('Giảng viên:', 'TS. Trần Văn Nam', false),
        ],
        showLeaveLink: true,
        leaveClassOption: const LeaveClassOption(
          id: 'xd201_def',
          courseCode: 'XD201',
          courseName: 'Kết cấu Bê tông Cốt thép 1',
          classGroup: '65KD1 • Nhóm 02',
          startPeriod: 1,
          endPeriod: 3,
          room: '302-H1',
          lecturer: 'TS. Trần Văn Nam',
        ),
      ),
    ];
  }

  List<Color> _dotsForDate(DateTime d) {
    final entries = _entriesForDate(d);
    if (entries.isEmpty) return const [];

    if (entries.any((e) => e.kind == ScheduleEntryKind.classSession)) {
      return const [Color(0xFF16A34A)];
    }

    switch (entries.first.kind) {
      case ScheduleEntryKind.classSession:
        return const [Color(0xFF16A34A)];
      case ScheduleEntryKind.exam:
        return const [Color(0xFFF97316)];
      case ScheduleEntryKind.onlineClass:
        return const [SaColors.primary];
      case ScheduleEntryKind.suspended:
        return const [SaColors.logoutFg];
    }
  }

  void _goToToday() {
    final target = DateTime(2026, 4, 24);
    setState(() {
      _selectedDate = target;
      _focusedMonth = DateTime(target.year, target.month, 1);
    });
  }

  Future<void> _handleSync() async {
    setState(() => _isSyncing = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _isSyncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã đồng bộ lịch học & khung giờ Tiết 1–15 từ HUCE.'),
      ),
    );
  }

  void _openLeaveForEntry(ScheduleEntryData entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentLeaveRequestScreen(
          initialClass: entry.leaveClassOption,
        ),
      ),
    );
  }

  void _handleAttendanceAction(ScheduleEntryData entry) {
    if (!entry.attendanceOpen) return;
    if (widget.onOpenAttendance != null) {
      widget.onOpenAttendance!.call();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mở điểm danh cho ${entry.title}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entriesForDate(_selectedDate);

    return Scaffold(
      backgroundColor: SaColors.border,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            color: SaColors.background,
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
                          offset: const Offset(0, -28),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildCalendarContainerCard(),
                                const SizedBox(height: 14),
                                _buildDateSummaryChip(entries.length),
                                const SizedBox(height: 12),
                                if (entries.isEmpty)
                                  _buildEmptyDayCard()
                                else
                                  for (int i = 0; i < entries.length; i++) ...[
                                    if (i > 0) const SizedBox(height: 14),
                                    _ScheduleDetailCard(
                                      entry: entries[i],
                                      onAttendanceTap: () =>
                                          _handleAttendanceAction(entries[i]),
                                      onLeaveTap: () =>
                                          _openLeaveForEntry(entries[i]),
                                    ),
                                  ],
                                const SizedBox(height: 18),
                                _buildLegendRow(),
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
      padding: const EdgeInsets.fromLTRB(16, 44, 16, 48),
      decoration: const BoxDecoration(
        color: SaColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                if (widget.onBackToHome != null) {
                  widget.onBackToHome!.call();
                } else {
                  Navigator.maybePop(context);
                }
              },
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Lịch học',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _goToToday,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Hôm nay',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _isSyncing ? null : _handleSync,
              child: SizedBox(
                width: 36,
                height: 36,
                child: _isSyncing
                    ? const Padding(
                        padding: EdgeInsets.all(9),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.sync_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarContainerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        children: [
          _buildModeSwitcher(),
          const SizedBox(height: 14),
          if (_viewMode == ScheduleViewMode.day) _buildDaySelectorBody(),
          if (_viewMode == ScheduleViewMode.week) _buildWeekSelectorBody(),
          if (_viewMode == ScheduleViewMode.month) _buildMonthSelectorBody(),
        ],
      ),
    );
  }

  Widget _buildModeSwitcher() {
    final tabs = [
      (ScheduleViewMode.day, 'Ngày'),
      (ScheduleViewMode.week, 'Tuần'),
      (ScheduleViewMode.month, 'Tháng'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SaColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SaColors.border),
      ),
      child: Row(
        children: tabs.map((tab) {
          final active = _viewMode == tab.$1;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(11),
              onTap: () => setState(() => _viewMode = tab.$1),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: active ? SaColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: Text(
                  tab.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : SaColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDaySelectorBody() {
    final neighborDates = List.generate(
      5,
      (i) => _selectedDate.add(Duration(days: i - 2)),
    );

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                _selectedDate = _selectedDate.subtract(const Duration(days: 1));
                _focusedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
              }),
              icon: const Icon(Icons.chevron_left_rounded, size: 20),
            ),
            Expanded(
              child: Text(
                _formatFullVietnameseDate(_selectedDate),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: SaColors.textPrimary,
                ),
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                _selectedDate = _selectedDate.add(const Duration(days: 1));
                _focusedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
              }),
              icon: const Icon(Icons.chevron_right_rounded, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: neighborDates.map((d) {
            final isSelected = _formatDateKey(d) == _formatDateKey(_selectedDate);
            final dots = _dotsForDate(d);
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selectedDate = d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? SaColors.primary : SaColors.background,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _dayStripShort[d.weekday - 1],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white70
                                : SaColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : SaColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildDotRow(dots, inverted: isSelected),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildWeekSelectorBody() {
    final monday = _mondayOf(_selectedDate);
    final sunday = monday.add(const Duration(days: 6));
    final weekDays = List.generate(7, (i) => monday.add(Duration(days: i)));
    final weekNum = _weekNumberOf(_selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tuần $weekNum • $_selectedSemester',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: SaColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatDdMm(monday)}/${monday.year} - ${_formatDdMm(sunday)}/${sunday.year}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: SaColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                _selectedDate = _selectedDate.subtract(const Duration(days: 7));
              }),
              icon: const Icon(Icons.chevron_left_rounded, size: 20),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                _selectedDate = _selectedDate.add(const Duration(days: 7));
              }),
              icon: const Icon(Icons.chevron_right_rounded, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(7, (index) {
            final d = weekDays[index];
            final isSelected = _formatDateKey(d) == _formatDateKey(_selectedDate);
            final isSunday = d.weekday == DateTime.sunday;
            final dots = _dotsForDate(d);

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selectedDate = d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? SaColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _weekdayShort[index],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white70
                                : (isSunday
                                    ? SaColors.logoutFg
                                    : SaColors.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : (isSunday
                                    ? SaColors.logoutFg
                                    : SaColors.textPrimary),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildDotRow(dots, inverted: isSelected),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildMonthSelectorBody() {
    final year = _focusedMonth.year;
    final month = _focusedMonth.month;
    final firstOfMonth = DateTime(year, month, 1);
    final startOffset = firstOfMonth.weekday - DateTime.monday;
    final gridStart = firstOfMonth.subtract(Duration(days: startOffset));
    final daysInGrid = List.generate(35, (i) => gridStart.add(Duration(days: i)));
    final monthLabel =
        'Tháng ${month.toString().padLeft(2, '0')}. $year';

    return Column(
      children: [
        Row(
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 16,
              color: SaColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              monthLabel,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: SaColors.textPrimary,
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                _focusedMonth = DateTime(year, month - 1, 1);
              }),
              icon: const Icon(Icons.chevron_left_rounded, size: 18),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() {
                _focusedMonth = DateTime(year, month + 1, 1);
              }),
              icon: const Icon(Icons.chevron_right_rounded, size: 18),
            ),
            const Spacer(),
            PopupMenuButton<String>(
              initialValue: _selectedSemester,
              onSelected: (val) => setState(() => _selectedSemester = val),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'Học kỳ 1', child: Text('Học kỳ 1')),
                PopupMenuItem(value: 'Học kỳ 2', child: Text('Học kỳ 2')),
                PopupMenuItem(value: 'Học kỳ Hè', child: Text('Học kỳ Hè')),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: SaColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _selectedSemester,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: SaColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(7, (i) {
            final isSun = i == 6;
            return Expanded(
              child: Center(
                child: Text(
                  _weekdayShort[i],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSun ? SaColors.logoutFg : SaColors.textSecondary,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daysInGrid.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: 42,
          ),
          itemBuilder: (context, index) {
            final d = daysInGrid[index];
            final inMonth = d.month == month;
            final isSelected = _formatDateKey(d) == _formatDateKey(_selectedDate);
            final isSun = d.weekday == DateTime.sunday;
            final dots = _dotsForDate(d);

            Color numColor = SaColors.textPrimary;
            if (!inMonth) {
              numColor = SaColors.textSecondary.withValues(alpha: 0.45);
            } else if (isSelected) {
              numColor = Colors.white;
            } else if (isSun) {
              numColor = SaColors.logoutFg;
            }

            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() {
                _selectedDate = d;
                _focusedMonth = DateTime(d.year, d.month, 1);
              }),
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: isSelected ? SaColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${d.day}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: numColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    _buildDotRow(dots, inverted: isSelected),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDotRow(List<Color> dots, {required bool inverted}) {
    if (dots.isEmpty) return const SizedBox(height: 5);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: dots.map((c) {
        return Container(
          width: 4.5,
          height: 4.5,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: inverted ? Colors.white : c,
            shape: BoxShape.circle,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDateSummaryChip(int count) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: SaColors.primary,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            _formatHeaderDateBadge(_selectedDate),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: SaColors.primarySoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count sự kiện',
            style: const TextStyle(
              color: SaColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyDayCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SaColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.event_available_outlined,
            size: 32,
            color: SaColors.textSecondary,
          ),
          SizedBox(height: 8),
          Text(
            'Không có lịch học hoặc lịch thi trong ngày này',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: SaColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendRow() {
    final legends = [
      ('Lịch học', const Color(0xFF16A34A)),
      ('Lịch thi', const Color(0xFFF97316)),
      ('Lịch trực tuyến', SaColors.primary),
      ('Tạm ngưng', SaColors.logoutFg),
    ];

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 14,
        runSpacing: 8,
        children: legends.map((item) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: item.$2,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                item.$1,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: SaColors.textSecondary,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBottomNav() {
    const currentTab = 1;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, 'Trang chủ'),
      (Icons.calendar_today_outlined, Icons.calendar_today_rounded, 'Lịch học'),
      (Icons.qr_code_scanner_outlined, Icons.qr_code_scanner_rounded, 'Điểm danh'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Hồ sơ'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: SaColors.surface,
        border: Border(top: BorderSide(color: SaColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (index) {
              final active = currentTab == index;
              final item = items[index];
              final color = active ? SaColors.primary : SaColors.textSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (index == 0) widget.onBackToHome?.call();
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
                          fontSize: 12,
                          color: color,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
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

class _ScheduleDetailCard extends StatelessWidget {
  final ScheduleEntryData entry;
  final VoidCallback onAttendanceTap;
  final VoidCallback onLeaveTap;

  const _ScheduleDetailCard({
    required this.entry,
    required this.onAttendanceTap,
    required this.onLeaveTap,
  });

  @override
  Widget build(BuildContext context) {
    final isExam = entry.kind == ScheduleEntryKind.exam;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExam
              ? const Color(0xFFFED7AA)
              : (entry.attendanceOpen
                  ? SaColors.primary.withValues(alpha: 0.35)
                  : SaColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (entry.slotBanner != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: SaColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: SaColors.border),
                  ),
                  child: Text(
                    entry.slotBanner!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: SaColors.textSecondary,
                    ),
                  ),
                ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: entry.statusBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  entry.statusText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: entry.statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: SaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            entry.subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: SaColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isExam ? const Color(0xFFFFF7ED) : SaColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: entry.details.map((row) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 86,
                        child: Text(
                          row.$1,
                          style: const TextStyle(
                            fontSize: 12,
                            color: SaColors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          row.$2,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: row.$3
                                ? SaColors.primary
                                : SaColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          if (entry.showAttendanceBanner) ...[
            const SizedBox(height: 10),
            entry.attendanceOpen
                ? SizedBox(
                    width: double.infinity,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: onAttendanceTap,
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [SaColors.primary, SaColors.primaryDark],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            'Điểm danh ngay',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SaColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: SaColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Điểm danh đã đóng',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: SaColors.textPrimary,
                                ),
                              ),
                              Text(
                                entry.attendanceSubtitle ??
                                    'Giảng viên đã tắt điểm danh',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: SaColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: SaColors.disabledBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Đã đóng',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: SaColors.disabledText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ],
          if (entry.showLeaveLink) ...[
            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                onPressed: onLeaveTap,
                icon: const Icon(Icons.edit_calendar_outlined, size: 15),
                label: const Text('Xin nghỉ / Xin tới muộn'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFD97706),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}