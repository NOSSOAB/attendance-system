import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'lecturer_home_screen.dart';

class LecturerCourseStat {
  final String code;
  final String title;
  final String semester;
  final int totalSessions;
  final int completedSessions;
  final double attendanceRate;
  final int warningCount;
  final int absentCount;

  const LecturerCourseStat({
    required this.code,
    required this.title,
    required this.semester,
    required this.totalSessions,
    required this.completedSessions,
    required this.attendanceRate,
    required this.warningCount,
    required this.absentCount,
  });
}

class LecturerStudentRiskItem {
  final String name;
  final String code;
  final String classCode;
  final int absentSessions;
  final int warningSessions;
  final String note;

  const LecturerStudentRiskItem({
    required this.name,
    required this.code,
    required this.classCode,
    required this.absentSessions,
    required this.warningSessions,
    required this.note,
  });
}

class LecturerStatsScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenProfile;

  const LecturerStatsScreen({
    super.key,
    this.onBack,
    this.onOpenHome,
    this.onOpenSchedule,
    this.onOpenAttendance,
    this.onOpenProfile,
  });

  @override
  State<LecturerStatsScreen> createState() => _LecturerStatsScreenState();
}

class _LecturerStatsScreenState extends State<LecturerStatsScreen> {
  String _selectedSemester = 'HK2 (2025-2026)';
  String _selectedClassFilter = 'Tất cả';

  final List<String> _semesters = const [
    'HK2 (2025-2026)',
    'HK1 (2025-2026)',
  ];

  final List<LecturerCourseStat> _courseStats = const [
    LecturerCourseStat(
      code: '65KD1',
      title: 'Kết cấu Bê tông Cốt thép 1',
      semester: 'HK2 (2025-2026)',
      totalSessions: 15,
      completedSessions: 10,
      attendanceRate: 93.8,
      warningCount: 3,
      absentCount: 2,
    ),
    LecturerCourseStat(
      code: '65KD2',
      title: 'Cơ học Đất & Nền móng',
      semester: 'HK2 (2025-2026)',
      totalSessions: 15,
      completedSessions: 9,
      attendanceRate: 91.4,
      warningCount: 4,
      absentCount: 3,
    ),
    LecturerCourseStat(
      code: '64KD1',
      title: 'Thiết kế Công trình Thép',
      semester: 'HK2 (2025-2026)',
      totalSessions: 15,
      completedSessions: 11,
      attendanceRate: 88.5,
      warningCount: 5,
      absentCount: 4,
    ),
    LecturerCourseStat(
      code: '64XD2',
      title: 'Kết cấu Công trình Dân dụng',
      semester: 'HK1 (2025-2026)',
      totalSessions: 15,
      completedSessions: 15,
      attendanceRate: 95.2,
      warningCount: 2,
      absentCount: 1,
    ),
  ];

  final List<LecturerStudentRiskItem> _riskStudents = const [
    LecturerStudentRiskItem(
      name: 'Nguyễn Tuấn Anh',
      code: '2021001',
      classCode: '65KD1',
      absentSessions: 3,
      warningSessions: 2,
      note: 'Vắng 3 buổi • Lệch BLE/GPS 2 lần',
    ),
    LecturerStudentRiskItem(
      name: 'Lê Minh Khôi',
      code: '2021014',
      classCode: '64KD1',
      absentSessions: 4,
      warningSessions: 1,
      note: 'Vượt ngưỡng cảnh báo vắng mặt',
    ),
    LecturerStudentRiskItem(
      name: 'Phạm Thảo Vy',
      code: '2021029',
      classCode: '65KD2',
      absentSessions: 2,
      warningSessions: 3,
      note: 'Cần đối chiếu xác thực thiết bị',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final semesterStats = _courseStats
        .where((c) => c.semester == _selectedSemester)
        .toList();

    final classOptions = ['Tất cả', ...semesterStats.map((e) => e.code)];
    final activeClass = classOptions.contains(_selectedClassFilter)
        ? _selectedClassFilter
        : 'Tất cả';

    final filteredStats = activeClass == 'Tất cả'
        ? semesterStats
        : semesterStats.where((e) => e.code == activeClass).toList();

    final avgRate = filteredStats.isEmpty
        ? 0.0
        : filteredStats.fold<double>(
              0,
              (sum, item) => sum + item.attendanceRate,
            ) /
            filteredStats.length;

    final totalWarnings =
        filteredStats.fold<int>(0, (sum, item) => sum + item.warningCount);
    final totalAbsents =
        filteredStats.fold<int>(0, (sum, item) => sum + item.absentCount);
    final completedSessions = filteredStats.fold<int>(
      0,
      (sum, item) => sum + item.completedSessions,
    );

    final filteredRisks = activeClass == 'Tất cả'
        ? _riskStudents
        : _riskStudents.where((s) => s.classCode == activeClass).toList();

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
                          offset: const Offset(0, -18),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildFilterCard(classOptions, activeClass),
                                const SizedBox(height: 12),
                                _buildDonutSummaryCard(
                                  avgRate: avgRate,
                                  warningCount: totalWarnings,
                                  absentCount: totalAbsents,
                                  activeClass: activeClass,
                                ),
                                const SizedBox(height: 12),
                                _buildOverviewGrid(
                                  avgRate: avgRate,
                                  completedSessions: completedSessions,
                                  warningCount: totalWarnings,
                                  absentCount: totalAbsents,
                                ),
                                const SizedBox(height: 18),
                                _buildSectionHeader(
                                  title: 'Chuyên cần theo lớp học phần',
                                  trailing: '${filteredStats.length} lớp',
                                ),
                                const SizedBox(height: 10),
                                ...filteredStats.map(_buildCourseStatCard),
                                const SizedBox(height: 12),
                                _buildSectionHeader(
                                  title: 'Sinh viên cần lưu ý chuyên cần',
                                  trailing: '${filteredRisks.length} SV',
                                ),
                                const SizedBox(height: 10),
                                if (filteredRisks.isEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: LecturerHomeColors.surface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: LecturerHomeColors.border,
                                      ),
                                    ),
                                    child: const Text(
                                      'Không có sinh viên cảnh báo chuyên cần trong bộ lọc hiện tại.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Be Vietnam Pro',
                                        fontSize: 12.5,
                                        color: LecturerHomeColors.textSecondary,
                                      ),
                                    ),
                                  )
                                else
                                  ...filteredRisks.map(_buildRiskStudentCard),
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
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 34),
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
              onTap: widget.onBack ?? widget.onOpenHome,
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thống kê giảng dạy',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Tổng hợp chuyên cần & ca dạy HUCE',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonutSummaryCard({
    required double avgRate,
    required int warningCount,
    required int absentCount,
    required String activeClass,
  }) {
    final safeRate = avgRate.clamp(0.0, 100.0);
    final issueWeight = (warningCount + absentCount).toDouble();
    final remainingRatio = (100.0 - safeRate).clamp(0.0, 100.0);
    final warningRatio = issueWeight == 0
        ? remainingRatio * 0.6
        : remainingRatio * (warningCount / issueWeight);
    final absentRatio = (remainingRatio - warningRatio).clamp(0.0, 100.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            height: 112,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(112, 112),
                  painter: _AttendanceDonutPainter(
                    presentPercent: safeRate,
                    warningPercent: warningRatio,
                    absentPercent: absentRatio,
                    trackColor: LecturerHomeColors.background,
                    presentColor: LecturerHomeColors.primary,
                    warningColor: LecturerHomeColors.warningText,
                    absentColor: LecturerHomeColors.dangerText,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${safeRate.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontFamily: 'Be Vietnam Pro',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: LecturerHomeColors.textPrimary,
                      ),
                    ),
                    const Text(
                      'Chuyên cần',
                      style: TextStyle(
                        fontFamily: 'Be Vietnam Pro',
                        fontSize: 10,
                        color: LecturerHomeColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeClass == 'Tất cả'
                      ? 'Phân bổ chuyên cần toàn khóa'
                      : 'Phân bổ lớp $activeClass',
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                _buildLegendRow(
                  color: LecturerHomeColors.primary,
                  label: 'Đúng giờ / Đạt chuẩn',
                  value: '${safeRate.toStringAsFixed(1)}%',
                ),
                const SizedBox(height: 7),
                _buildLegendRow(
                  color: LecturerHomeColors.warningText,
                  label: 'Cảnh báo BLE/GPS',
                  value: '$warningCount lượt',
                ),
                const SizedBox(height: 7),
                _buildLegendRow(
                  color: LecturerHomeColors.dangerText,
                  label: 'Vắng mặt ghi nhận',
                  value: '$absentCount lượt',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendRow({
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 11.5,
              color: LecturerHomeColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Be Vietnam Pro',
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: LecturerHomeColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String trailing,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Be Vietnam Pro',
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: LecturerHomeColors.textPrimary,
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(
            fontFamily: 'Be Vietnam Pro',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: LecturerHomeColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterCard(List<String> classOptions, String activeClass) {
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
              const Text(
                'Học kỳ:',
                style: TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: LecturerHomeColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _semesters.map((sem) {
                    final selected = _selectedSemester == sem;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedSemester = sem;
                        _selectedClassFilter = 'Tất cả';
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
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
                          sem,
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : LecturerHomeColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: classOptions.map((code) {
                final selected = activeClass == code;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedClassFilter = code),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? LecturerHomeColors.primarySoft
                            : LecturerHomeColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? LecturerHomeColors.primary
                              : LecturerHomeColors.border,
                        ),
                      ),
                      child: Text(
                        code == 'Tất cả' ? 'Tất cả lớp' : 'Lớp $code',
                        style: TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? LecturerHomeColors.primary
                              : LecturerHomeColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewGrid({
    required double avgRate,
    required int completedSessions,
    required int warningCount,
    required int absentCount,
  }) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.58,
      children: [
        _buildMetricCard(
          title: 'Chuyên cần TB',
          value: '${avgRate.toStringAsFixed(1)}%',
          icon: Icons.pie_chart_outline_rounded,
          color: LecturerHomeColors.primary,
          bg: LecturerHomeColors.primarySoft,
        ),
        _buildMetricCard(
          title: 'Ca đã chốt sổ',
          value: '$completedSessions ca',
          icon: Icons.verified_outlined,
          color: LecturerHomeColors.successText,
          bg: LecturerHomeColors.successBg,
        ),
        _buildMetricCard(
          title: 'Cảnh báo BLE/GPS',
          value: '$warningCount lượt',
          icon: Icons.sensors_off_rounded,
          color: LecturerHomeColors.warningText,
          bg: LecturerHomeColors.warningBg,
        ),
        _buildMetricCard(
          title: 'Vắng mặt ghi nhận',
          value: '$absentCount lượt',
          icon: Icons.person_off_outlined,
          color: LecturerHomeColors.dangerText,
          bg: LecturerHomeColors.dangerBg,
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              Icon(icon, size: 17, color: color),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Be Vietnam Pro',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseStatCard(LecturerCourseStat item) {
    final progress = (item.attendanceRate / 100).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: LecturerHomeColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.code,
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${item.attendanceRate.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: LecturerHomeColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 7,
              value: progress,
              backgroundColor: LecturerHomeColors.primarySoft,
              valueColor: const AlwaysStoppedAnimation<Color>(
                LecturerHomeColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tiến độ: ${item.completedSessions}/${item.totalSessions} buổi',
                style: const TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 11.5,
                  color: LecturerHomeColors.textSecondary,
                ),
              ),
              Text(
                'Cảnh báo: ${item.warningCount} • Vắng: ${item.absentCount}',
                style: const TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: LecturerHomeColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRiskStudentCard(LecturerStudentRiskItem student) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: LecturerHomeColors.warningBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: LecturerHomeColors.warningText,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${student.name} • ${student.code}',
                  style: const TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lớp ${student.classCode} • ${student.note}',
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
    );
  }

  Widget _buildBottomNav() {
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
              final item = items[index];
              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (index == 0) widget.onOpenHome?.call();
                    if (index == 1) widget.onOpenSchedule?.call();
                    if (index == 2) widget.onOpenAttendance?.call();
                    if (index == 3) widget.onOpenProfile?.call();
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.$1,
                        size: 22,
                        color: LecturerHomeColors.textSecondary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        style: const TextStyle(
                          fontFamily: 'Be Vietnam Pro',
                          fontSize: 11,
                          color: LecturerHomeColors.textSecondary,
                          fontWeight: FontWeight.w500,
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

class _AttendanceDonutPainter extends CustomPainter {
  final double presentPercent;
  final double warningPercent;
  final double absentPercent;
  final Color trackColor;
  final Color presentColor;
  final Color warningColor;
  final Color absentColor;

  const _AttendanceDonutPainter({
    required this.presentPercent,
    required this.warningPercent,
    required this.absentPercent,
    required this.trackColor,
    required this.presentColor,
    required this.warningColor,
    required this.absentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 11.0;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (math.min(size.width, size.height) - strokeWidth) / 2,
    );

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    double startAngle = -math.pi / 2;

    void drawSegment(double percent, Color color) {
      if (percent <= 0) return;
      final sweep = (percent / 100.0).clamp(0.0, 1.0) * math.pi * 2;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }

    drawSegment(presentPercent, presentColor);
    drawSegment(warningPercent, warningColor);
    drawSegment(absentPercent, absentColor);
  }

  @override
  bool shouldRepaint(covariant _AttendanceDonutPainter oldDelegate) {
    return oldDelegate.presentPercent != presentPercent ||
        oldDelegate.warningPercent != warningPercent ||
        oldDelegate.absentPercent != absentPercent;
  }
}