import 'dart:async';
import 'package:flutter/material.dart';
import 'lecturer_home_screen.dart';
import 'lecturer_periods.dart';

enum LecturerAttendanceStatus { present, warning, absent, makeupDone }

class LecturerMakeupReasonOption {
  final String title;
  final String subtitle;

  const LecturerMakeupReasonOption({
    required this.title,
    required this.subtitle,
  });
}

class LecturerStudentAttendanceItem {
  final String stt;
  final String code;
  final String name;
  final String classCode;
  final String timeRecorded;
  final String signalDetail;
  String verificationNote;
  LecturerAttendanceStatus status;

  LecturerStudentAttendanceItem({
    required this.stt,
    required this.code,
    required this.name,
    required this.classCode,
    required this.timeRecorded,
    required this.signalDetail,
    required this.verificationNote,
    required this.status,
  });
}

class LecturerAttendanceSessionInfo {
  final String id;
  final String courseCode;
  final String courseTitle;
  final String classCode;
  final String room;
  final String lecturerName;
  final int startPeriod;
  final int endPeriod;
  final int totalStudents;
  final int sessionIndex;
  final int totalSessions;
  final String lockCode;
  final int autoOpenDurationMinutes;
  String lockedAtText;
  bool isGateOpen;
  bool isLocked;
  bool isManualOverride;

  LecturerAttendanceSessionInfo({
    required this.id,
    required this.courseCode,
    required this.courseTitle,
    required this.classCode,
    required this.room,
    required this.lecturerName,
    required this.startPeriod,
    required this.endPeriod,
    required this.totalStudents,
    required this.sessionIndex,
    required this.totalSessions,
    required this.lockCode,
    this.autoOpenDurationMinutes = 15,
    this.lockedAtText = '08:00',
    required this.isGateOpen,
    this.isLocked = false,
    this.isManualOverride = false,
  });
}

class LecturerAttendanceScreen extends StatefulWidget {
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenProfile;

  const LecturerAttendanceScreen({
    super.key,
    this.onOpenHome,
    this.onOpenSchedule,
    this.onOpenProfile,
  });

  @override
  State<LecturerAttendanceScreen> createState() =>
      _LecturerAttendanceScreenState();
}

class _LecturerAttendanceScreenState extends State<LecturerAttendanceScreen> {
  final int _selectedSessionIdx = 0;
  int _statusFilter = 0; // 0: Tất cả, 1: Có mặt, 2: Cảnh báo, 3: Chưa có mặt
  final TextEditingController _searchController = TextEditingController();
  Timer? _autoClockTimer;

  static const List<LecturerMakeupReasonOption> _makeupReasons = [
    LecturerMakeupReasonOption(
      title: 'Lỗi thiết bị / Bluetooth (BLE)',
      subtitle:
          'Thiết bị của sinh viên chập chờn Bluetooth, hết pin hoặc lỗi tương thích app.',
    ),
    LecturerMakeupReasonOption(
      title: 'Lệch vị trí GPS phòng học P.302-H1',
      subtitle:
          'Trôi tín hiệu định vị tầng cao tòa nhà H1 HUCE (> 50m).',
    ),
    LecturerMakeupReasonOption(
      title: 'Sinh viên có mặt trực tiếp tại lớp',
      subtitle:
          'Giảng viên đối chiếu trực quan thực tế tại giảng đường lúc bắt đầu ca.',
    ),
    LecturerMakeupReasonOption(
      title: 'Có đơn xin phép / Công tác Đoàn - Hội',
      subtitle:
          'Giấy cử đi thi đấu, phong trào Đoàn Thanh niên trường có duyệt trước.',
    ),
  ];

  final List<LecturerAttendanceSessionInfo> _sessions = [
    LecturerAttendanceSessionInfo(
      id: 'att-1',
      courseCode: 'XD201',
      courseTitle: 'Kết cấu Bê tông Cốt thép 1',
      classCode: '65KD1',
      room: 'P.302-H1',
      lecturerName: 'TS. Trần Văn Nam',
      startPeriod: 1,
      endPeriod: 3,
      totalStudents: 62,
      sessionIndex: 10,
      totalSessions: 15,
      lockCode: 'HUCE-9826',
      autoOpenDurationMinutes: 15,
      lockedAtText: '08:00',
      isGateOpen: false,
    ),
    LecturerAttendanceSessionInfo(
      id: 'att-2',
      courseCode: 'XD105',
      courseTitle: 'Cơ học Đất & Nền móng',
      classCode: '65KD2',
      room: 'P.204-A1',
      lecturerName: 'TS. Trần Văn Nam',
      startPeriod: 7,
      endPeriod: 9,
      totalStudents: 58,
      sessionIndex: 8,
      totalSessions: 15,
      lockCode: 'HUCE-4410',
      autoOpenDurationMinutes: 15,
      lockedAtText: '14:15',
      isGateOpen: false,
    ),
  ];

  final Map<String, List<LecturerStudentAttendanceItem>> _studentsBySession = {
    'att-1': [
      LecturerStudentAttendanceItem(
        stt: '01',
        code: '2021001',
        name: 'Nguyễn Tuấn Anh',
        classCode: '65KD1',
        timeRecorded: '06:34',
        signalDetail: 'Face AI • BLE',
        verificationNote: 'Lỗi BLE: Ngoài vùng sóng',
        status: LecturerAttendanceStatus.warning,
      ),
      LecturerStudentAttendanceItem(
        stt: '02',
        code: '2021002',
        name: 'Vũ Tiến Dũng',
        classCode: '65KD1',
        timeRecorded: '06:36',
        signalDetail: 'Face AI • BLE',
        verificationNote: 'Lỗi GPS: Lệch 35m',
        status: LecturerAttendanceStatus.warning,
      ),
      LecturerStudentAttendanceItem(
        stt: '03',
        code: '2021008',
        name: 'Đặng Thu Hà',
        classCode: '65KD1',
        timeRecorded: '--:--',
        signalDetail: 'Chưa quét',
        verificationNote: 'Chưa quét Face / BLE',
        status: LecturerAttendanceStatus.absent,
      ),
      LecturerStudentAttendanceItem(
        stt: '04',
        code: '2021011',
        name: 'Trần Văn Hùng',
        classCode: '65KD1',
        timeRecorded: '06:31:12',
        signalDetail: 'Face AI + BLE',
        verificationNote: '06:31:12 • Face AI + BLE',
        status: LecturerAttendanceStatus.present,
      ),
      LecturerStudentAttendanceItem(
        stt: '05',
        code: '2021014',
        name: 'Lê Thị Mai',
        classCode: '65KD1',
        timeRecorded: '06:32:08',
        signalDetail: 'Face AI + BLE',
        verificationNote: '06:32:08 • Face AI + BLE',
        status: LecturerAttendanceStatus.present,
      ),
      LecturerStudentAttendanceItem(
        stt: '06',
        code: '2021019',
        name: 'Hoàng Minh Đức',
        classCode: '65KD1',
        timeRecorded: '06:33:45',
        signalDetail: 'Face AI + BLE',
        verificationNote: '06:33:45 • Face AI + BLE',
        status: LecturerAttendanceStatus.present,
      ),
    ],
    'att-2': [
      LecturerStudentAttendanceItem(
        stt: '01',
        code: '2021108',
        name: 'Phạm Quang Huy',
        classCode: '65KD2',
        timeRecorded: '--:--',
        signalDetail: 'Chờ mở ca',
        verificationNote: 'Chưa mở cổng điểm danh ca chiều',
        status: LecturerAttendanceStatus.absent,
      ),
      LecturerStudentAttendanceItem(
        stt: '02',
        code: '2021114',
        name: 'Đỗ Khánh Linh',
        classCode: '65KD2',
        timeRecorded: '12:35:10',
        signalDetail: 'Face AI + BLE',
        verificationNote: '12:35:10 • Face AI + BLE',
        status: LecturerAttendanceStatus.present,
      ),
    ],
  };

  final Map<String, List<LecturerStudentAttendanceItem>>
      _makeupHistoryBySession = {
    'att-1': [
      LecturerStudentAttendanceItem(
        stt: '02',
        code: '2021002',
        name: 'Vũ Tiến Dũng',
        classCode: '65KD1',
        timeRecorded: '07:05',
        signalDetail: 'Duyệt bù',
        verificationNote: 'Lỗi GPS lệch 35m',
        status: LecturerAttendanceStatus.makeupDone,
      ),
      LecturerStudentAttendanceItem(
        stt: '03',
        code: '2021008',
        name: 'Đặng Thu Hà',
        classCode: '65KD1',
        timeRecorded: '07:08',
        signalDetail: 'Duyệt bù',
        verificationNote: 'Lỗi thiết bị / Bluetooth (BLE)',
        status: LecturerAttendanceStatus.makeupDone,
      ),
    ],
    'att-2': [],
  };

  LecturerAttendanceSessionInfo get _currentSession =>
      _sessions[_selectedSessionIdx];

  List<LecturerStudentAttendanceItem> get _currentStudents =>
      _studentsBySession[_currentSession.id] ?? const [];

  List<LecturerStudentAttendanceItem> get _currentMakeupHistory =>
      _makeupHistoryBySession[_currentSession.id] ?? const [];

  @override
  void initState() {
    super.initState();
    _syncFirst15MinAutoGate();
    _autoClockTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => setState(_syncFirst15MinAutoGate),
    );
  }

  @override
  void dispose() {
    _autoClockTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  int _parseHhMmToMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return 0;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return h * 60 + m;
  }

  String _formatMinutesToHhMm(int totalMinutes) {
    final normalized = ((totalMinutes % 1440) + 1440) % 1440;
    final h = (normalized ~/ 60).toString().padLeft(2, '0');
    final m = (normalized % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  int _currentMinuteOfDay() {
    final now = DateTime.now();
    return now.hour * 60 + now.minute;
  }

  int _sessionStartMinute(LecturerAttendanceSessionInfo session) {
    final startSlot = LecturerPeriodsConfig.ofPeriod(session.startPeriod);
    return _parseHhMmToMinutes(startSlot.startText);
  }

  int _first15MinEndMinute(LecturerAttendanceSessionInfo session) {
    return _sessionStartMinute(session) + session.autoOpenDurationMinutes;
  }

  bool _isInFirst15Minutes(LecturerAttendanceSessionInfo session) {
    final nowMin = _currentMinuteOfDay();
    final startMin = _sessionStartMinute(session);
    final end15Min = _first15MinEndMinute(session);
    return nowMin >= startMin && nowMin < end15Min;
  }

  void _syncFirst15MinAutoGate() {
    for (final s in _sessions) {
      if (s.isLocked || s.isManualOverride) continue;
      s.isGateOpen = _isInFirst15Minutes(s);
    }
  }

  void _toggleManualGate(LecturerAttendanceSessionInfo session, bool nextOpen) {
    if (session.isLocked) return;
    setState(() {
      session.isManualOverride = true;
      session.isGateOpen = nextOpen;
    });
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[parts.length - 2][0]}${parts.last[0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'SV';
  }

  void _openMakeupSheet({LecturerStudentAttendanceItem? initialStudent}) {
    final session = _currentSession;
    if (session.isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ca dạy đã chốt sổ, hãy mở lại ca nếu cần duyệt bù.'),
        ),
      );
      return;
    }

    final candidates = _currentStudents
        .where((s) => s.status != LecturerAttendanceStatus.present)
        .toList();
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tất cả sinh viên trong danh sách đã có mặt.'),
        ),
      );
      return;
    }

    final mssvController = TextEditingController(
      text: initialStudent?.code ?? '',
    );
    String mssvQuery = initialStudent?.code ?? '';
    int selectedMatchIdx = 0;
    LecturerMakeupReasonOption selectedReason = _makeupReasons.first;
    final noteController = TextEditingController(
      text:
          'Sinh viên ngồi bàn 3 dãy A, đối chiếu thẻ sinh viên đúng giờ ca ${session.startPeriod}.',
    );

    List<LecturerStudentAttendanceItem> filterByMssv(String raw) {
      final q = raw.trim().toLowerCase();
      if (q.isEmpty) return candidates;
      return candidates
          .where((s) => s.code.toLowerCase().contains(q))
          .toList();
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LecturerHomeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final matches = filterByMssv(mssvQuery);
            final safeIdx =
                matches.isEmpty ? 0 : selectedMatchIdx.clamp(0, matches.length - 1);
            final LecturerStudentAttendanceItem? activeStudent =
                matches.isNotEmpty ? matches[safeIdx] : null;
            final nowClock = _formatMinutesToHhMm(_currentMinuteOfDay());
            final history = _currentMakeupHistory;

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  14,
                  16,
                  MediaQuery.of(context).viewInsets.bottom + 18,
                ),
                child: SingleChildScrollView(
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
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: LecturerHomeColors.primarySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.fact_check_rounded,
                              color: LecturerHomeColors.primary,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Điểm danh bù thủ công',
                                  style: TextStyle(
                                    fontFamily: 'Be Vietnam Pro',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: LecturerHomeColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${session.courseTitle} • ${session.classCode} • ${session.room}',
                                  style: const TextStyle(
                                    fontFamily: 'Be Vietnam Pro',
                                    fontSize: 11.5,
                                    color: LecturerHomeColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: LecturerHomeColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: LecturerHomeColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'SINH VIÊN CẦN XỬ LÝ DUYỆT BÙ',
                                    style: TextStyle(
                                      fontFamily: 'Be Vietnam Pro',
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: LecturerHomeColors.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 152,
                                  height: 34,
                                  child: TextField(
                                    controller: mssvController,
                                    keyboardType: TextInputType.number,
                                    onChanged: (val) => setSheetState(() {
                                      mssvQuery = val;
                                      selectedMatchIdx = 0;
                                    }),
                                    style: const TextStyle(
                                      fontFamily: 'Be Vietnam Pro',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: LecturerHomeColors.textPrimary,
                                    ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 7,
                                      ),
                                      hintText: 'Tìm theo MSSV...',
                                      hintStyle: const TextStyle(
                                        fontFamily: 'Be Vietnam Pro',
                                        fontSize: 11,
                                        color: LecturerHomeColors.textSecondary,
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.search_rounded,
                                        size: 15,
                                        color: LecturerHomeColors.primary,
                                      ),
                                      prefixIconConstraints:
                                          const BoxConstraints(
                                        minWidth: 28,
                                        minHeight: 18,
                                      ),
                                      suffixIcon: mssvQuery.isNotEmpty
                                          ? GestureDetector(
                                              onTap: () {
                                                mssvController.clear();
                                                setSheetState(() {
                                                  mssvQuery = '';
                                                  selectedMatchIdx = 0;
                                                });
                                              },
                                              child: const Icon(
                                                Icons.close_rounded,
                                                size: 15,
                                                color: LecturerHomeColors
                                                    .textSecondary,
                                              ),
                                            )
                                          : null,
                                      filled: true,
                                      fillColor: LecturerHomeColors.surface,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: LecturerHomeColors.border,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: LecturerHomeColors.primary,
                                          width: 1.3,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (activeStudent == null)
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person_search_outlined,
                                    size: 18,
                                    color: LecturerHomeColors.textSecondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Không tìm thấy sinh viên có MSSV "$mssvQuery".',
                                      style: const TextStyle(
                                        fontFamily: 'Be Vietnam Pro',
                                        fontSize: 12,
                                        color: LecturerHomeColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      mssvController.clear();
                                      setSheetState(() {
                                        mssvQuery = '';
                                        selectedMatchIdx = 0;
                                      });
                                    },
                                    child: const Text(
                                      'Xóa lọc',
                                      style: TextStyle(
                                        fontFamily: 'Be Vietnam Pro',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: LecturerHomeColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else ...[
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: LecturerHomeColors.primarySoft,
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      _initials(activeStudent.name),
                                      style: const TextStyle(
                                        fontFamily: 'Be Vietnam Pro',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: LecturerHomeColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          activeStudent.name,
                                          style: const TextStyle(
                                            fontFamily: 'Be Vietnam Pro',
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color:
                                                LecturerHomeColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          'MSSV: ${activeStudent.code} • Lớp: ${activeStudent.classCode}',
                                          style: const TextStyle(
                                            fontFamily: 'Be Vietnam Pro',
                                            fontSize: 11,
                                            color:
                                                LecturerHomeColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: activeStudent.status ==
                                              LecturerAttendanceStatus.warning
                                          ? LecturerHomeColors.warningBg
                                          : LecturerHomeColors.dangerBg,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      activeStudent.status ==
                                              LecturerAttendanceStatus.warning
                                          ? 'Cảnh báo'
                                          : 'Vắng',
                                      style: TextStyle(
                                        fontFamily: 'Be Vietnam Pro',
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: activeStudent.status ==
                                                LecturerAttendanceStatus.warning
                                            ? LecturerHomeColors.warningText
                                            : LecturerHomeColors.dangerText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (matches.length > 1) ...[
                                const SizedBox(height: 8),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: List.generate(matches.length, (i) {
                                      final item = matches[i];
                                      final isSel = i == safeIdx;
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 6),
                                        child: ChoiceChip(
                                          selected: isSel,
                                          label: Text(
                                            '${item.code} • ${item.name}',
                                            style: TextStyle(
                                              fontFamily: 'Be Vietnam Pro',
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: isSel
                                                  ? Colors.white
                                                  : LecturerHomeColors
                                                      .textPrimary,
                                            ),
                                          ),
                                          selectedColor:
                                              LecturerHomeColors.primary,
                                          backgroundColor:
                                              LecturerHomeColors.surface,
                                          onSelected: (_) => setSheetState(
                                            () => selectedMatchIdx = i,
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'LÝ DO DUYỆT BÙ *',
                        style: TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: LecturerHomeColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ..._makeupReasons.map((option) {
                        final active = selectedReason.title == option.title;
                        return GestureDetector(
                          onTap: () =>
                              setSheetState(() => selectedReason = option),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: active
                                  ? LecturerHomeColors.primarySoft
                                  : LecturerHomeColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: active
                                    ? LecturerHomeColors.primary
                                    : LecturerHomeColors.border,
                                width: active ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  active
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  size: 18,
                                  color: active
                                      ? LecturerHomeColors.primary
                                      : LecturerHomeColors.textSecondary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        option.title,
                                        style: TextStyle(
                                          fontFamily: 'Be Vietnam Pro',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: active
                                              ? LecturerHomeColors.primary
                                              : LecturerHomeColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        option.subtitle,
                                        style: const TextStyle(
                                          fontFamily: 'Be Vietnam Pro',
                                          fontSize: 10.5,
                                          color:
                                              LecturerHomeColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const Text(
                        'Ghi chú của Giảng viên',
                        style: TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: LecturerHomeColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: noteController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: LecturerHomeColors.background,
                          contentPadding: const EdgeInsets.all(10),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: LecturerHomeColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: LecturerHomeColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Thời gian ghi nhận bù: $nowClock • GV: ${session.lecturerName}',
                        style: const TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 10.5,
                          color: LecturerHomeColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                          backgroundColor: LecturerHomeColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: activeStudent == null
                            ? null
                            : () {
                                final customNote = noteController.text.trim();
                                setState(() {
                                  activeStudent.status =
                                      LecturerAttendanceStatus.present;
                                  activeStudent.verificationNote =
                                      customNote.isEmpty
                                          ? 'Đã duyệt bù • ${selectedReason.title}'
                                          : 'Đã duyệt bù • ${selectedReason.title} ($customNote)';
                                  final list = _makeupHistoryBySession[
                                      session.id] ??= [];
                                  list.insert(
                                    0,
                                    LecturerStudentAttendanceItem(
                                      stt: activeStudent.stt,
                                      code: activeStudent.code,
                                      name: activeStudent.name,
                                      classCode: activeStudent.classCode,
                                      timeRecorded: nowClock,
                                      signalDetail: 'Đã bù',
                                      verificationNote: selectedReason.title,
                                      status: LecturerAttendanceStatus
                                          .makeupDone,
                                    ),
                                  );
                                });
                                Navigator.pop(ctx);
                              },
                        icon: const Icon(Icons.check_circle_outline_rounded,
                            size: 18),
                        label: const Text(
                          'Xác nhận điểm danh bù',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (history.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ĐÃ DUYỆT BÙ TRONG CA NÀY (${history.length} SV)',
                              style: const TextStyle(
                                fontFamily: 'Be Vietnam Pro',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: LecturerHomeColors.textSecondary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: LecturerHomeColors.successBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'Hoàn tất',
                                style: TextStyle(
                                  fontFamily: 'Be Vietnam Pro',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: LecturerHomeColors.successText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ...history.take(3).map(
                              (h) => Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: LecturerHomeColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: LecturerHomeColors.border,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${h.name} (${h.code})',
                                            style: const TextStyle(
                                              fontFamily: 'Be Vietnam Pro',
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: LecturerHomeColors
                                                  .textPrimary,
                                            ),
                                          ),
                                          Text(
                                            '${h.verificationNote} • ${h.timeRecorded}',
                                            style: const TextStyle(
                                              fontFamily: 'Be Vietnam Pro',
                                              fontSize: 10.5,
                                              color: LecturerHomeColors
                                                  .textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: LecturerHomeColors.successBg,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'Đã bù',
                                        style: TextStyle(
                                          fontFamily: 'Be Vietnam Pro',
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: LecturerHomeColors.successText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmLockAttendance(LecturerAttendanceSessionInfo session) {
    final nowClock = _formatMinutesToHhMm(_currentMinuteOfDay());
    setState(() {
      session.isLocked = true;
      session.isGateOpen = false;
      session.lockedAtText = nowClock;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã chốt sổ điểm danh ca dạy lớp ${session.classCode} lúc $nowClock.',
        ),
      ),
    );
  }

  void _reopenAttendanceSession(LecturerAttendanceSessionInfo session) {
    setState(() {
      session.isLocked = false;
      session.isManualOverride = true;
      session.isGateOpen = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã mở lại sổ điểm danh lớp ${session.classCode}.'),
      ),
    );
  }

  List<LecturerStudentAttendanceItem> get _filteredStudents {
    final q = _searchController.text.trim().toLowerCase();
    return _currentStudents.where((item) {
      final matchesFilter = switch (_statusFilter) {
        1 => item.status == LecturerAttendanceStatus.present,
        2 => item.status == LecturerAttendanceStatus.warning,
        3 => item.status == LecturerAttendanceStatus.absent,
        _ => true,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.code.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final session = _currentSession;
    final students = _currentStudents;

    final presentCount = students
        .where((s) => s.status == LecturerAttendanceStatus.present)
        .length;
    final warningCount = students
        .where((s) => s.status == LecturerAttendanceStatus.warning)
        .length;
    final absentCount = students
        .where((s) => s.status == LecturerAttendanceStatus.absent)
        .length;

    final autoProgress = (presentCount / session.totalStudents).clamp(0.0, 1.0);
    final percentLabel = '${(autoProgress * 100).toStringAsFixed(1)}%';
    final filtered = _filteredStudents;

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
                        _buildHeader(context),
                        Transform.translate(
                          offset: const Offset(0, -24),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildSessionSummaryCard(
                                  session: session,
                                  presentCount: presentCount,
                                  autoProgress: autoProgress,
                                  percentLabel: percentLabel,
                                ),
                                const SizedBox(height: 12),
                                _buildGateControlCard(session),
                                const SizedBox(height: 12),
                                _buildMetricCardsRow(
                                  presentCount: presentCount,
                                  warningCount: warningCount,
                                  absentCount: absentCount,
                                ),
                                const SizedBox(height: 14),
                                _buildStudentRosterCard(
                                  session: session,
                                  filtered: filtered,
                                ),
                                const SizedBox(height: 14),
                                _buildLockButton(session),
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 44),
      decoration: const BoxDecoration(
        color: LecturerHomeColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onOpenHome ?? () => Navigator.maybePop(context),
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Điểm danh ca dạy',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tự động mở 15 phút đầu ca • BLE + GPS + Face AI',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _openMakeupSheet(),
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionSummaryCard({
    required LecturerAttendanceSessionInfo session,
    required int presentCount,
    required double autoProgress,
    required String percentLabel,
  }) {
    final slotLabel = LecturerPeriodsConfig.formatRange(
      session.startPeriod,
      session.endPeriod,
    );

    return Container(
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
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: LecturerHomeColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  session.classCode,
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${session.totalStudents} SV • ${session.room} • $slotLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11.5,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: session.isLocked
                      ? LecturerHomeColors.subtleBox
                      : LecturerHomeColors.successBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  session.isLocked ? 'Đã chốt sổ' : 'Ca đang diễn ra',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: session.isLocked
                        ? LecturerHomeColors.textSecondary
                        : LecturerHomeColors.successText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            session.courseTitle,
            style: const TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: LecturerHomeColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tiến độ điểm danh tự động',
                style: TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: LecturerHomeColors.textSecondary,
                ),
              ),
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 12,
                    color: LecturerHomeColors.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: '$presentCount',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: LecturerHomeColors.primary,
                      ),
                    ),
                    TextSpan(
                      text: '/${session.totalStudents} SV ($percentLabel)',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: autoProgress,
              minHeight: 8,
              backgroundColor: LecturerHomeColors.subtleBox,
              valueColor: const AlwaysStoppedAnimation<Color>(
                LecturerHomeColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGateControlCard(LecturerAttendanceSessionInfo session) {
    final slot = LecturerPeriodsConfig.ofPeriod(session.startPeriod);
    final autoEndLabel =
        _formatMinutesToHhMm(_first15MinEndMinute(session));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: session.isGateOpen
                  ? LecturerHomeColors.successText
                  : LecturerHomeColors.textSecondary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Cổng điểm danh: ',
                      style: TextStyle(
                        fontFamily: 'Be Vietnam Pro',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: LecturerHomeColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: session.isGateOpen
                            ? LecturerHomeColors.successBg
                            : LecturerHomeColors.subtleBox,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        session.isGateOpen ? 'ĐANG MỞ' : 'ĐÃ ĐÓNG',
                        style: TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: session.isGateOpen
                              ? LecturerHomeColors.successText
                              : LecturerHomeColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Tự động ${slot.startText} - $autoEndLabel • Gạt nút mở/đóng thủ công',
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11.5,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: session.isGateOpen,
            activeTrackColor: LecturerHomeColors.primary,
            onChanged: session.isLocked
                ? null
                : (val) => _toggleManualGate(session, val),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCardsRow({
    required int presentCount,
    required int warningCount,
    required int absentCount,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildStatusMetricCard(
            bg: LecturerHomeColors.successBg.withValues(alpha: 0.65),
            border: LecturerHomeColors.successText.withValues(alpha: 0.25),
            fg: LecturerHomeColors.successText,
            icon: Icons.check_circle_outline_rounded,
            label: 'Đã có mặt',
            count: presentCount.toString().padLeft(2, '0'),
            sub: 'Face + BLE chuẩn',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatusMetricCard(
            bg: LecturerHomeColors.warningBg.withValues(alpha: 0.65),
            border: LecturerHomeColors.warningText.withValues(alpha: 0.25),
            fg: LecturerHomeColors.warningText,
            icon: Icons.warning_amber_rounded,
            label: 'Cảnh báo',
            count: warningCount.toString().padLeft(2, '0'),
            sub: 'Lệch GPS / BLE',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatusMetricCard(
            bg: LecturerHomeColors.dangerBg.withValues(alpha: 0.65),
            border: LecturerHomeColors.dangerText.withValues(alpha: 0.25),
            fg: LecturerHomeColors.dangerText,
            icon: Icons.cancel_outlined,
            label: 'Chưa có mặt',
            count: absentCount.toString().padLeft(2, '0'),
            sub: 'Chưa điểm danh',
          ),
        ),
      ],
    );
  }

  Widget _buildStatusMetricCard({
    required Color bg,
    required Color border,
    required Color fg,
    required IconData icon,
    required String label,
    required String count,
    required String sub,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: fg.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentRosterCard({
    required LecturerAttendanceSessionInfo session,
    required List<LecturerStudentAttendanceItem> filtered,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.groups_rounded,
                size: 18,
                color: LecturerHomeColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'DANH SÁCH SINH VIÊN (${session.totalStudents})',
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: LecturerHomeColors.primarySoft,
                  foregroundColor: LecturerHomeColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _openMakeupSheet(),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 15),
                label: const Text(
                  'Điểm danh bù nhanh',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Tìm theo Tên hoặc Mã sinh viên...',
                    hintStyle: const TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 12,
                      color: LecturerHomeColors.textSecondary,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: LecturerHomeColors.textSecondary,
                    ),
                    filled: true,
                    fillColor: LecturerHomeColors.background,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: LecturerHomeColors.border,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: LecturerHomeColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: LecturerHomeColors.background,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(
                    () => _statusFilter = (_statusFilter + 1) % 4,
                  ),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: LecturerHomeColors.border),
                    ),
                    child: const Icon(
                      Icons.filter_list_rounded,
                      size: 19,
                      color: LecturerHomeColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  'STT',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
              ),
              SizedBox(
                width: 68,
                child: Text(
                  'MÃ SV',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'HỌ VÀ TÊN',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
              ),
              Text(
                'TRẠNG THÁI',
                style: TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: LecturerHomeColors.textSecondary,
                ),
              ),
            ],
          ),
          const Divider(height: 14, color: LecturerHomeColors.border),
          ...filtered.map((item) => _buildStudentRow(item)),
        ],
      ),
    );
  }

  Widget _buildStudentRow(LecturerStudentAttendanceItem item) {
    final canMakeup = item.status != LecturerAttendanceStatus.present;

    Widget badge;
    if (item.status == LecturerAttendanceStatus.present) {
      badge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: LecturerHomeColors.successBg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Text(
          'Có mặt',
          style: TextStyle(
            fontFamily: 'Be Vietnam Pro',
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: LecturerHomeColors.successText,
          ),
        ),
      );
    } else if (item.status == LecturerAttendanceStatus.warning) {
      badge = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: LecturerHomeColors.warningBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Cảnh báo',
              style: TextStyle(
                fontFamily: 'Be Vietnam Pro',
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: LecturerHomeColors.warningText,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: LecturerHomeColors.warningBg.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'Điểm danh bù',
              style: TextStyle(
                fontFamily: 'Be Vietnam Pro',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: LecturerHomeColors.warningText,
              ),
            ),
          ),
        ],
      );
    } else {
      badge = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: LecturerHomeColors.dangerBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Vắng',
              style: TextStyle(
                fontFamily: 'Be Vietnam Pro',
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: LecturerHomeColors.dangerText,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: LecturerHomeColors.warningBg.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'Điểm danh bù',
              style: TextStyle(
                fontFamily: 'Be Vietnam Pro',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: LecturerHomeColors.warningText,
              ),
            ),
          ),
        ],
      );
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: canMakeup ? () => _openMakeupSheet(initialStudent: item) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: LecturerHomeColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: LecturerHomeColors.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              child: Text(
                item.stt,
                style: const TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 12,
                  color: LecturerHomeColors.textSecondary,
                ),
              ),
            ),
            SizedBox(
              width: 66,
              child: Text(
                item.code,
                style: const TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: LecturerHomeColors.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: LecturerHomeColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.verificationNote,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 11,
                      color: item.status == LecturerAttendanceStatus.warning
                          ? LecturerHomeColors.warningText
                          : item.status == LecturerAttendanceStatus.absent
                              ? LecturerHomeColors.dangerText
                              : LecturerHomeColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            badge,
          ],
        ),
      ),
    );
  }

  Widget _buildLockButton(LecturerAttendanceSessionInfo session) {
    if (session.isLocked) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(46),
          foregroundColor: LecturerHomeColors.primary,
          side: const BorderSide(color: LecturerHomeColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => _reopenAttendanceSession(session),
        icon: const Icon(Icons.lock_open_rounded, size: 18),
        label: Text(
          'Đã chốt sổ (${session.lockedAtText}) • Mở lại sổ',
          style: const TextStyle(
            fontFamily: 'Be Vietnam Pro',
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: LecturerHomeColors.danger,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      onPressed: () => _confirmLockAttendance(session),
      icon: const Icon(Icons.lock_outline_rounded, size: 18),
      label: const Text(
        'Chốt điểm danh ca dạy',
        style: TextStyle(
          fontFamily: 'Be Vietnam Pro',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    const currentTab = 2;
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
                    if (index == 1) widget.onOpenSchedule?.call();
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
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 11,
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