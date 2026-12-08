import 'package:flutter/material.dart';
import 'sa_periods.dart';
import 'sa_theme.dart';
import 'student_attendance_screen.dart';
import 'student_attendance_stats_screen.dart';
import 'student_leave_request_screen.dart';
import 'student_profile_screen.dart';
import 'student_schedule_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenLeaveRequest;

  const StudentHomeScreen({
    super.key,
    this.onOpenSchedule,
    this.onOpenAttendance,
    this.onOpenProfile,
    this.onOpenNotifications,
    this.onOpenLeaveRequest,
  });

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  final int _currentTab = 0;

  void _backToHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openSchedule() {
    if (widget.onOpenSchedule != null) {
      widget.onOpenSchedule!.call();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentScheduleScreen(
          onBackToHome: _backToHome,
          onOpenAttendance: _openAttendance,
          onOpenProfile: _openProfile,
        ),
      ),
    );
  }

  void _openAttendance() {
    if (widget.onOpenAttendance != null) {
      widget.onOpenAttendance!.call();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentAttendanceScreen(
          onBackToHome: _backToHome,
          onOpenSchedule: _openSchedule,
          onOpenProfile: _openProfile,
        ),
      ),
    );
  }

  void _openProfile() {
    if (widget.onOpenProfile != null) {
      widget.onOpenProfile!.call();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentProfileScreen(
          onBackToHome: _backToHome,
          onOpenSchedule: _openSchedule,
          onOpenAttendance: _openAttendance,
        ),
      ),
    );
  }

  void _openAttendanceStats() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentAttendanceStatsScreen(
          onBackToHome: _backToHome,
          onOpenSchedule: _openSchedule,
          onOpenAttendance: _openAttendance,
          onOpenProfile: _openProfile,
          onOpenNotifications: _openNotifications,
        ),
      ),
    );
  }

  void _openLeaveRequest() {
    if (widget.onOpenLeaveRequest != null) {
      widget.onOpenLeaveRequest!.call();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const StudentLeaveRequestScreen(
          initialClass: LeaveClassOption(
            id: 'xd201_home',
            courseCode: 'XD201',
            courseName: 'Kết cấu Bê tông Cốt thép 1',
            classGroup: '65KD1 • Nhóm 02',
            startPeriod: 1,
            endPeriod: 3,
            room: 'Phòng 302-H1',
            lecturer: 'TS. Trần Văn Nam',
          ),
        ),
      ),
    );
  }

  void _openNotifications() {
    if (widget.onOpenNotifications != null) {
      widget.onOpenNotifications!.call();
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(16, 18, 16, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông báo',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: SaColors.textPrimary,
              ),
            ),
            SizedBox(height: 12),
            Text(
              '• Giảng viên TS. Trần Văn Nam đã mở điểm danh môn XD201 (Tiết 1 - 3).',
              style: TextStyle(fontSize: 13, color: SaColors.textPrimary),
            ),
            SizedBox(height: 8),
            Text(
              '• Ca học tiếp theo: Cơ học Đất & Nền móng (Tiết 7 - 9, Phòng 204-A1).',
              style: TextStyle(fontSize: 13, color: SaColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  void _handleTabTap(int index) {
    if (index == 0) {
      _backToHome();
    } else if (index == 1) {
      _openSchedule();
    } else if (index == 2) {
      _openAttendance();
    } else if (index == 3) {
      _openProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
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
                        _buildHeaderAndHeroCard(),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildUtilitiesSection(),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildUpcomingClassesSection(),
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

  Widget _buildHeaderAndHeroCard() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 44, 16, 60),
          decoration: const BoxDecoration(
            color: SaColors.primary,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: 'Xin chào, ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: 'Nguyễn Văn A',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'MSSV: 123456 • Lớp: 65KD1',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildNotificationButton(hasUnread: true),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildActiveAttendanceCard(),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationButton({required bool hasUnread}) {
    return Material(
      color: Colors.white.withValues(alpha: 0.16),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _openNotifications,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: 22,
              ),
              if (hasUnread)
                Positioned(
                  top: 9,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: SaColors.logoutFg,
                      shape: BoxShape.circle,
                      border: Border.all(color: SaColors.primary, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveAttendanceCard() {
    final activeSlotText = SaClassScheduleConfig.formatPeriodRange(1, 3);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SaColors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: SaColors.successBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 3.5,
                        backgroundColor: SaColors.successText,
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'ĐANG MỞ ĐIỂM DANH',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: SaColors.successText,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: SaColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'XD201',
                  style: TextStyle(
                    color: SaColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: SaColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: SaColors.border),
                ),
                child: const Text(
                  '3 TC',
                  style: TextStyle(
                    color: SaColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Kết cấu Bê tông Cốt thép 1',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: SaColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Lớp học phần: 65KD1 • Nhóm 02',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: SaColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SaColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Thời gian:',
                  value: activeSlotText,
                ),
                const SizedBox(height: 8),
                const _InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Địa điểm:',
                  value: 'Phòng 302-H1',
                ),
                const SizedBox(height: 8),
                const _InfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Giảng viên:',
                  value: 'TS. Trần Văn Nam',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 7,
                child: ElevatedButton(
                  onPressed: _openAttendance,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text(
                    'Điểm danh ngay',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: OutlinedButton(
                  onPressed: _openLeaveRequest,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Xin phép',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUtilitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Tiện ích sinh viên',
                style: TextStyle(
                  color: SaColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: _openLeaveRequest,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Xin phép',
                style: TextStyle(
                  color: SaColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _UtilityCard(
                  icon: Icons.calendar_month_outlined,
                  iconBg: SaColors.primarySoft,
                  iconColor: SaColors.primary,
                  title: 'Lịch học & Lịch thi',
                  subtitle: 'Xem TKB tuần & thi',
                  onTap: _openSchedule,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _UtilityCard(
                  icon: Icons.fact_check_outlined,
                  iconBg: SaColors.successBg,
                  iconColor: SaColors.successText,
                  title: 'Thống kê chuyên cần',
                  subtitle: 'Tỷ lệ đi học & vắng',
                  onTap: _openAttendanceStats,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingClassesSection() {
    final afternoonStart = SaClassScheduleConfig.ofPeriod(7).startText;
    final afternoonEnd = SaClassScheduleConfig.ofPeriod(9).endText;
    final morningStart = SaClassScheduleConfig.ofPeriod(1).startText;
    final morningEnd = SaClassScheduleConfig.ofPeriod(3).endText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Ca học tiếp theo',
              style: TextStyle(
                color: SaColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: SaColors.primarySoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                '2 ca',
                style: TextStyle(
                  color: SaColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: _openSchedule,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Xem TKB',
                style: TextStyle(
                  color: SaColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _UpcomingClassCard(
          timeTag: 'CHIỀU NAY • $afternoonStart - $afternoonEnd',
          timeTagBg: SaColors.primarySoft,
          timeTagColor: SaColors.primary,
          statusBadge: 'Chưa tới ca',
          statusBg: SaColors.disabledBg,
          statusColor: SaColors.disabledText,
          credits: '3 TC',
          title: 'Cơ học Đất & Nền móng',
          subtitle: 'Mã HP: XD105 • Tiết 7 - 9',
          room: 'Phòng 204-A1 • Nhà A1',
          lecturer: 'ThS. Lê Quang Hưng',
          onTap: _openSchedule,
        ),
        const SizedBox(height: 12),
        _UpcomingClassCard(
          timeTag: 'SÁNG MAI • $morningStart - $morningEnd',
          timeTagBg: SaColors.disabledBg,
          timeTagColor: SaColors.textPrimary,
          statusBadge: 'Ngày mai',
          statusBg: SaColors.primarySoft,
          statusColor: SaColors.primary,
          credits: '3 TC',
          title: 'Cấu trúc Dữ liệu & Giải thuật',
          subtitle: 'Mã HP: IT204 • Tiết 1 - 3',
          room: 'Phòng P.MAY 4-H1 • Nhà H1',
          lecturer: 'TS. Nguyễn Minh Hải',
          onTap: _openSchedule,
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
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
              final active = _currentTab == index;
              final item = items[index];
              final color = active ? SaColors.primary : SaColors.textSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () => _handleTabTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(active ? item.$2 : item.$1, size: 22, color: color),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: SaColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: SaColors.textSecondary,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: SaColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _UtilityCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _UtilityCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SaColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: SaColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SaColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SaColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingClassCard extends StatelessWidget {
  final String timeTag;
  final Color timeTagBg;
  final Color timeTagColor;
  final String statusBadge;
  final Color statusBg;
  final Color statusColor;
  final String credits;
  final String title;
  final String subtitle;
  final String room;
  final String lecturer;
  final VoidCallback? onTap;

  const _UpcomingClassCard({
    required this.timeTag,
    required this.timeTagBg,
    required this.timeTagColor,
    required this.statusBadge,
    required this.statusBg,
    required this.statusColor,
    required this.credits,
    required this.title,
    required this.subtitle,
    required this.room,
    required this.lecturer,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SaColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SaColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: timeTagBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        timeTag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: timeTagColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusBadge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: SaColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: SaColors.border),
                    ),
                    child: Text(
                      credits,
                      style: const TextStyle(
                        color: SaColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SaColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SaColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SaColors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: SaColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            room,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: SaColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 16,
                          color: SaColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Giảng viên: $lecturer',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: SaColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}