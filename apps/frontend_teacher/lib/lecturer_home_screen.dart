import 'package:flutter/material.dart';

class LecturerHomeColors {
  static const primary = Color(0xFF165DFF);
  static const primaryDark = Color(0xFF0E42D2);
  static const primarySoft = Color(0xFFEBF2FF);
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E8F0);
  static const subtleBox = Color(0xFFF1F5F9);
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const successBg = Color(0xFFDCFCE7);
  static const successText = Color(0xFF166534);
  static const warningBg = Color(0xFFFEF3C7);
  static const warningText = Color(0xFF92400E);
  static const danger = Color(0xFFDC2626);
  static const dangerBg = Color(0xFFFEE2E2);
  static const dangerText = Color(0xFF991B1B);
}

class LecturerCourseItem {
  final String code;
  final String title;
  final String room;
  final String timeSlot;
  final int presentCount;
  final int totalStudents;
  final bool isOpen;

  const LecturerCourseItem({
    required this.code,
    required this.title,
    required this.room,
    required this.timeSlot,
    required this.presentCount,
    required this.totalStudents,
    this.isOpen = false,
  });
}

class LecturerLeaveItem {
  final String id;
  final String studentName;
  final String studentCode;
  final String courseTitle;
  final String typeLabel;
  final String reason;
  final String timeLabel;
  String status;

  LecturerLeaveItem({
    required this.id,
    required this.studentName,
    required this.studentCode,
    required this.courseTitle,
    required this.typeLabel,
    required this.reason,
    required this.timeLabel,
    this.status = 'Chờ duyệt',
  });
}

class LecturerHomeScreen extends StatefulWidget {
  final String lecturerName;
  final String lecturerCode;
  final String department;
  final int unreadNotifications;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenStats;

  const LecturerHomeScreen({
    super.key,
    this.lecturerName = 'TS. Trần Văn Nam',
    this.lecturerCode = 'GV0842',
    this.department = 'Khoa XD Dân dụng & CN',
    this.unreadNotifications = 3,
    this.onOpenNotifications,
    this.onOpenSchedule,
    this.onOpenAttendance,
    this.onOpenProfile,
    this.onOpenStats,
  });

  @override
  State<LecturerHomeScreen> createState() => _LecturerHomeScreenState();
}

class _LecturerHomeScreenState extends State<LecturerHomeScreen> {
  final List<LecturerCourseItem> _courses = const [
    LecturerCourseItem(
      code: '65KD1',
      title: 'Kết cấu Bê tông Cốt thép 1',
      room: 'Phòng 302-H1 • Nhà H1',
      timeSlot: '06:30 - 09:10 • Tiết 1 - 3',
      presentCount: 54,
      totalStudents: 62,
      isOpen: true,
    ),
    LecturerCourseItem(
      code: '65KD2',
      title: 'Cơ học Đất & Nền móng',
      room: 'Phòng 204-A1 • Nhà A1',
      timeSlot: '12:30 - 15:10 • Chiều nay',
      presentCount: 0,
      totalStudents: 58,
      isOpen: false,
    ),
    LecturerCourseItem(
      code: '64KD1',
      title: 'Thiết kế Công trình Thép',
      room: 'Phòng 305-H1 • Nhà H1',
      timeSlot: '06:30 - 09:10 • Ngày mai',
      presentCount: 0,
      totalStudents: 55,
      isOpen: false,
    ),
  ];

  final List<LecturerLeaveItem> _requests = [
    LecturerLeaveItem(
      id: 'REQ-01',
      studentName: 'Trần Hoàng Nam',
      studentCode: '2021004',
      courseTitle: 'Kết cấu Bê tông Cốt thép 1 (65KD1)',
      typeLabel: 'Xin tới muộn',
      reason: 'Kẹt xe tuyến Giải Phóng, dự kiến vào lớp lúc 06:45.',
      timeLabel: 'Hôm nay • 06:15',
    ),
    LecturerLeaveItem(
      id: 'REQ-02',
      studentName: 'Đặng Thu Hà',
      studentCode: '2021008',
      courseTitle: 'Kết cấu Bê tông Cốt thép 1 (65KD1)',
      typeLabel: 'Xin nghỉ phép',
      reason: 'Có giấy cử tham gia hoạt động cấp trường.',
      timeLabel: 'Hôm nay • 06:05',
    ),
  ];

  void _handleNotificationPress() {
    if (widget.onOpenNotifications != null) {
      widget.onOpenNotifications!.call();
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LecturerHomeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Thông báo giảng viên',
                style: TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: LecturerHomeColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ..._requests.map(
                (r) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.notifications_active_outlined,
                    color: LecturerHomeColors.primary,
                  ),
                  title: Text(
                    '${r.studentName} • ${r.typeLabel}',
                    style: const TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    '${r.courseTitle} • ${r.timeLabel}',
                    style: const TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateRequestStatus(LecturerLeaveItem item, String newStatus) {
    setState(() {
      item.status = newStatus;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$newStatus đơn ${item.typeLabel.toLowerCase()} của ${item.studentName}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCourse = _courses.firstWhere(
      (c) => c.isOpen,
      orElse: () => _courses.first,
    );
    final pendingCount = _requests.where((r) => r.status == 'Chờ duyệt').length;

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
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        Transform.translate(
                          offset: const Offset(0, -18),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildActiveSessionCard(
                                  activeCourse,
                                  pendingCount,
                                ),
                                const SizedBox(height: 16),
                                _buildUtilitiesRow(),
                                const SizedBox(height: 20),
                                _buildSectionHeader(
                                  title: 'Ca dạy tiếp theo',
                                  trailing: '${_courses.length - 1} ca',
                                  onTrailingTap: widget.onOpenSchedule,
                                ),
                                const SizedBox(height: 10),
                                ..._courses.skip(1).map(
                                      (course) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 12),
                                        child: _buildCourseCard(course),
                                      ),
                                    ),
                                const SizedBox(height: 8),
                                _buildSectionHeader(
                                  title: 'Đơn xin nghỉ / Tới muộn',
                                  trailing: '$pendingCount chờ duyệt',
                                  onTrailingTap: _handleNotificationPress,
                                ),
                                const SizedBox(height: 10),
                                ..._requests.map(
                                  (req) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _buildLeaveRequestCard(req),
                                  ),
                                ),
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
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 36),
      decoration: const BoxDecoration(
        color: LecturerHomeColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào, ${widget.lecturerName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Mã GV: ${widget.lecturerCode} • ${widget.department}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _handleNotificationPress,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                    if (widget.unreadNotifications > 0)
                      Positioned(
                        top: 9,
                        right: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: LecturerHomeColors.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSessionCard(
    LecturerCourseItem course,
    int pendingCount,
  ) {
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LecturerHomeColors.successBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'ĐANG TRONG CA DẠY',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.successText,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: LecturerHomeColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  course.code,
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: LecturerHomeColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: LecturerHomeColors.border),
                ),
                child: const Text(
                  '3 TC',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            course.title,
            style: const TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: LecturerHomeColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Lớp học phần: ${course.code} • Sĩ số: ${course.totalStudents} SV',
            style: const TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: LecturerHomeColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LecturerHomeColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: LecturerHomeColors.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Thời gian:',
                      style: TextStyle(
                        fontFamily: 'Be Vietnam Pro',
                        fontSize: 12,
                        color: LecturerHomeColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        course.timeSlot,
                        style: const TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: LecturerHomeColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: LecturerHomeColors.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Địa điểm:',
                      style: TextStyle(
                        fontFamily: 'Be Vietnam Pro',
                        fontSize: 12,
                        color: LecturerHomeColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        course.room,
                        style: const TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: LecturerHomeColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              backgroundColor: LecturerHomeColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: widget.onOpenAttendance ??
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Mở điểm danh ca dạy lớp ${course.code} ($pendingCount đơn chờ duyệt).',
                      ),
                    ),
                  );
                },
            child: const Text(
              'Mở điểm danh ca dạy',
              style: TextStyle(
                fontFamily: 'Be Vietnam Pro',
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUtilitiesRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader(
          title: 'Tiện ích giảng viên',
          trailing: 'Tất cả',
          onTrailingTap: widget.onOpenStats,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: widget.onOpenSchedule,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: LecturerHomeColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: LecturerHomeColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: LecturerHomeColors.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          color: LecturerHomeColors.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Lịch',
                        style: TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: LecturerHomeColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: widget.onOpenStats,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: LecturerHomeColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: LecturerHomeColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: LecturerHomeColors.successBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.bar_chart_rounded,
                          color: LecturerHomeColors.successText,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Thống kê',
                        style: TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: LecturerHomeColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String trailing,
    VoidCallback? onTrailingTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Be Vietnam Pro',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: LecturerHomeColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: onTrailingTap,
          child: Text(
            trailing,
            style: const TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: LecturerHomeColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCourseCard(LecturerCourseItem course) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: widget.onOpenSchedule,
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
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: LecturerHomeColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: LecturerHomeColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: LecturerHomeColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Mã HP: ${course.code} • Sĩ số: ${course.totalStudents} SV',
                    style: const TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 11.5,
                      color: LecturerHomeColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Phòng: ${course.room}',
                    style: const TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 11,
                      color: LecturerHomeColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: LecturerHomeColors.primarySoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                course.timeSlot.split('•').first.trim(),
                style: const TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: LecturerHomeColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveRequestCard(LecturerLeaveItem item) {
    Color chipBg = LecturerHomeColors.warningBg;
    Color chipFg = LecturerHomeColors.warningText;
    if (item.status == 'Đã duyệt') {
      chipBg = LecturerHomeColors.successBg;
      chipFg = LecturerHomeColors.successText;
    } else if (item.status == 'Từ chối') {
      chipBg = LecturerHomeColors.dangerBg;
      chipFg = LecturerHomeColors.dangerText;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${item.studentName} (${item.studentCode})',
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.status == 'Chờ duyệt' ? item.typeLabel : item.status,
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: chipFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${item.courseTitle} • ${item.timeLabel}',
            style: const TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: LecturerHomeColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.reason,
            style: const TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 12,
              color: LecturerHomeColors.textPrimary,
            ),
          ),
          if (item.status == 'Chờ duyệt') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(38),
                      foregroundColor: LecturerHomeColors.dangerText,
                      side: const BorderSide(color: LecturerHomeColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _updateRequestStatus(item, 'Từ chối'),
                    child: const Text(
                      'Từ chối',
                      style: TextStyle(
                        fontFamily: 'Be Vietnam Pro',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(38),
                      backgroundColor: LecturerHomeColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _updateRequestStatus(item, 'Đã duyệt'),
                    child: const Text(
                      'Duyệt đơn',
                      style: TextStyle(
                        fontFamily: 'Be Vietnam Pro',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    const currentTab = 0;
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
                    if (index == 1) widget.onOpenSchedule?.call();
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