import 'package:flutter/material.dart';
import 'sa_theme.dart';

class CourseStatItem {
  final String code;
  final String name;
  final String lecturer;
  final int credits;
  final int attended;
  final int total;
  final int excusedCount;
  final String badgeText;
  final Color badgeBg;
  final Color badgeFg;
  final Color barColor;

  const CourseStatItem({
    required this.code,
    required this.name,
    required this.lecturer,
    required this.credits,
    required this.attended,
    required this.total,
    this.excusedCount = 0,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeFg,
    required this.barColor,
  });

  double get ratio => total == 0 ? 1.0 : (attended / total).clamp(0.0, 1.0);
  int get percent => (ratio * 100).round();
}

class StudentAttendanceStatsScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenNotifications;

  const StudentAttendanceStatsScreen({
    super.key,
    this.onBackToHome,
    this.onOpenSchedule,
    this.onOpenAttendance,
    this.onOpenProfile,
    this.onOpenNotifications,
  });

  @override
  State<StudentAttendanceStatsScreen> createState() =>
      _StudentAttendanceStatsScreenState();
}

class _StudentAttendanceStatsScreenState
    extends State<StudentAttendanceStatsScreen> {
  String _selectedYear = '2025 - 2026';
  String _selectedSemester = 'Học kỳ 2 (2025 - 2026)';
  int _selectedFilterIndex = 0;

  static const List<String> _years = [
    '2025 - 2026',
    '2024 - 2025',
    '2023 - 2024',
  ];

  static const List<String> _filters = [
    'Tất cả (4)',
    'Nguy cơ (1)',
    'Đúng giờ (3)',
  ];

  static const List<CourseStatItem> _courses = [
    CourseStatItem(
      code: 'XD201',
      name: 'Kết cấu Bê tông Cốt thép 1',
      lecturer: 'TS. Trần Văn Nam',
      credits: 3,
      attended: 15,
      total: 15,
      badgeText: 'Chuyên cần',
      badgeBg: SaColors.successBg,
      badgeFg: SaColors.successText,
      barColor: Color(0xFF16A34A),
    ),
    CourseStatItem(
      code: 'XD105',
      name: 'Cơ học Đất & Nền móng',
      lecturer: 'ThS. Lê Quang Hưng',
      credits: 3,
      attended: 9,
      total: 10,
      badgeText: 'Cảnh báo',
      badgeBg: SaColors.warningBg,
      badgeFg: SaColors.warningText,
      barColor: Color(0xFFF97316),
    ),
    CourseStatItem(
      code: 'IT204',
      name: 'Cấu trúc Dữ liệu & Giải thuật 2',
      lecturer: 'TS. Nguyễn Minh Hải',
      credits: 3,
      attended: 12,
      total: 12,
      badgeText: 'Chuyên cần',
      badgeBg: SaColors.successBg,
      badgeFg: SaColors.successText,
      barColor: Color(0xFF16A34A),
    ),
    CourseStatItem(
      code: 'XD203',
      name: 'Sức bền Vật liệu 1',
      lecturer: 'PGS.TS. Đỗ Hoàng Long',
      credits: 3,
      attended: 11,
      total: 12,
      excusedCount: 1,
      badgeText: 'Có phép',
      badgeBg: SaColors.primarySoft,
      badgeFg: SaColors.primary,
      barColor: SaColors.primary,
    ),
    CourseStatItem(
      code: 'CNTT202',
      name: 'Tin học ứng dụng trong XD',
      lecturer: 'GV. ThS. Vũ Mạnh Cường',
      credits: 2,
      attended: 9,
      total: 9,
      badgeText: 'Đúng giờ',
      badgeBg: SaColors.successBg,
      badgeFg: SaColors.successText,
      barColor: Color(0xFF16A34A),
    ),
  ];

  List<CourseStatItem> get _filteredCourses {
    if (_selectedFilterIndex == 1) {
      return _courses.where((c) => c.percent < 95).toList();
    }
    if (_selectedFilterIndex == 2) {
      return _courses.where((c) => c.percent == 100).toList();
    }
    return _courses;
  }

  void _openSemesterPickerSheet() {
    String tempYear = _selectedYear;
    String tempSemester = _selectedSemester;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Chọn học kỳ & Năm học',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: SaColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'NĂM HỌC',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: SaColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: _years.map((y) {
                      final active = tempYear == y;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setModalState(() => tempYear = y),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? SaColors.primary
                                  : SaColors.background,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: active
                                    ? SaColors.primary
                                    : SaColors.border,
                              ),
                            ),
                            child: Text(
                              y,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: active
                                    ? Colors.white
                                    : SaColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'DANH SÁCH HỌC KỲ',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: SaColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _SemesterOptionCard(
                    title: 'Học kỳ 2 ($tempYear)',
                    subtitle: '6 môn học • 18 tín chỉ • Đang diễn ra',
                    tag: 'Hiện tại',
                    rateText: '98.2%',
                    selected: tempSemester.startsWith('Học kỳ 2'),
                    onTap: () => setModalState(
                      () => tempSemester = 'Học kỳ 2 ($tempYear)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _SemesterOptionCard(
                    title: 'Học kỳ 1 ($tempYear)',
                    subtitle: '6 môn học • 17 tín chỉ • Đã kết thúc',
                    tag: 'Hoàn thành',
                    rateText: '96.8%',
                    selected: tempSemester.startsWith('Học kỳ 1'),
                    onTap: () => setModalState(
                      () => tempSemester = 'Học kỳ 1 ($tempYear)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _SemesterOptionCard(
                    title: 'Học kỳ Hè ($tempYear)',
                    subtitle: '2 môn học • 5 tín chỉ • Đã kết thúc',
                    tag: 'Hoàn thành',
                    rateText: '100%',
                    selected: tempSemester.startsWith('Học kỳ Hè'),
                    onTap: () => setModalState(
                      () => tempSemester = 'Học kỳ Hè ($tempYear)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedYear = tempYear;
                          _selectedSemester = tempSemester;
                        });
                        Navigator.pop(sheetCtx);
                      },
                      icon: const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18,
                      ),
                      label: const Text('Xác nhận chọn học kỳ'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      child: const Text('Đóng / Hủy'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleList = _filteredCourses;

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
                                _buildOverallSummaryCard(),
                                const SizedBox(height: 14),
                                _buildFilterTabs(),
                                const SizedBox(height: 12),
                                for (int i = 0; i < visibleList.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 12),
                                  _CourseStatCard(item: visibleList[i]),
                                ],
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
      padding: const EdgeInsets.fromLTRB(16, 44, 16, 46),
      decoration: const BoxDecoration(
        color: SaColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Row(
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
                  'Thống Kê Chuyên Cần',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Material(
                color: Colors.white.withValues(alpha: 0.16),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: widget.onOpenNotifications ?? () {},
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
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _openSemesterPickerSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Năm học $_selectedYear',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _openSemesterPickerSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedSemester,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverallSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tỷ lệ chuyên cần toàn khóa',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: SaColors.textSecondary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: SaColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  '• Đủ điều kiện thi',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SaColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '98.2%',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: SaColors.primary,
                ),
              ),
              SizedBox(width: 6),
              Text(
                '/ 100%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: SaColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 62,
                height: 62,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: 0.982,
                      strokeWidth: 6,
                      backgroundColor: SaColors.disabledBg,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        SaColors.primary,
                      ),
                    ),
                    const Center(
                      child: Text(
                        '98%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: SaColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: _SummaryCountBox(
                  value: '30',
                  label: 'Có mặt',
                  valueColor: SaColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: _SummaryCountBox(
                  value: '01',
                  label: 'Đi muộn',
                  valueColor: Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: _SummaryCountBox(
                  value: '00',
                  label: 'Vắng mặt',
                  valueColor: SaColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 16,
                  color: Color(0xFFD97706),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Chuỗi 18 ngày chuyên cần liên tục',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF92400E),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: Color(0xFF16A34A),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'An toàn: Được nghỉ tối đa 3 buổi trước ngưỡng 20%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF166534),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Row(
      children: List.generate(_filters.length, (i) {
        final active = _selectedFilterIndex == i;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == _filters.length - 1 ? 0 : 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => setState(() => _selectedFilterIndex = i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? SaColors.primary : SaColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: active ? SaColors.primary : SaColors.border,
                  ),
                ),
                child: Text(
                  _filters[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : SaColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildBottomNav() {
    const activeTab = 0;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, 'Trang chủ'),
      (Icons.calendar_today_outlined, Icons.calendar_today_rounded, 'Lịch học'),
      (
        Icons.qr_code_scanner_outlined,
        Icons.qr_code_scanner_rounded,
        'Điểm danh',
      ),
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
              final active = activeTab == index;
              final item = items[index];
              final color = active ? SaColors.primary : SaColors.textSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (index == 0) widget.onBackToHome?.call();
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

class _SummaryCountBox extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const _SummaryCountBox({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: SaColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: SaColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseStatCard extends StatelessWidget {
  final CourseStatItem item;

  const _CourseStatCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: SaColors.primarySoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.code,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SaColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '• ${item.credits} TC',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: SaColors.textSecondary,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item.badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.badgeText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: item.badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.name,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: SaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'GV: ${item.lecturer}',
            style: const TextStyle(
              fontSize: 12,
              color: SaColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Tiến độ: ${item.attended}/${item.total} buổi${item.excusedCount > 0 ? ' (${item.excusedCount} có phép)' : ''}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: SaColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '${item.percent}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: item.barColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: item.ratio,
              minHeight: 7,
              backgroundColor: SaColors.disabledBg,
              valueColor: AlwaysStoppedAnimation<Color>(item.barColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _SemesterOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String tag;
  final String rateText;
  final bool selected;
  final VoidCallback onTap;

  const _SemesterOptionCard({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.rateText,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? SaColors.primarySoft.withValues(alpha: 0.45)
              : SaColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? SaColors.primary : SaColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 18,
              color: selected ? SaColors.primary : SaColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: SaColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: SaColors.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: SaColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: SaColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chuyên cần tích lũy: $rateText',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: SaColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}