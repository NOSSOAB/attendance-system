import 'student_controller.dart';
import '../portal_scope.dart';
import '../../core/api/auth_api_service.dart';
import 'package:flutter/material.dart';
import 'sa_theme.dart';
import 'student_attendance_stats_screen.dart';
import 'student_account_screens.dart';

class StudentProfileData {
  final String fullName;
  final String studentCode;
  final String programType;
  final String cohort;
  final String attendanceRate;
  final String examEligibility;
  final String accumulatedCredits;
  final String email;
  final String faculty;
  final String major;
  final String className;
  final String advisorName;
  final String phone;
  final String address;
  final String bioNote;

  const StudentProfileData({
    required this.fullName,
    required this.studentCode,
    required this.programType,
    required this.cohort,
    required this.attendanceRate,
    required this.examEligibility,
    required this.accumulatedCredits,
    required this.email,
    required this.faculty,
    required this.major,
    required this.className,
    required this.advisorName,
    required this.phone,
    required this.address,
    required this.bioNote,
  });

  StudentProfileData copyWith({
    String? fullName,
    String? studentCode,
    String? programType,
    String? cohort,
    String? attendanceRate,
    String? examEligibility,
    String? accumulatedCredits,
    String? email,
    String? faculty,
    String? major,
    String? className,
    String? advisorName,
    String? phone,
    String? address,
    String? bioNote,
  }) {
    return StudentProfileData(
      fullName: fullName ?? this.fullName,
      studentCode: studentCode ?? this.studentCode,
      programType: programType ?? this.programType,
      cohort: cohort ?? this.cohort,
      attendanceRate: attendanceRate ?? this.attendanceRate,
      examEligibility: examEligibility ?? this.examEligibility,
      accumulatedCredits: accumulatedCredits ?? this.accumulatedCredits,
      email: email ?? this.email,
      faculty: faculty ?? this.faculty,
      major: major ?? this.major,
      className: className ?? this.className,
      advisorName: advisorName ?? this.advisorName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      bioNote: bioNote ?? this.bioNote,
    );
  }
}

class StudentProfileScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onLogout;

  const StudentProfileScreen({
    super.key,
    this.onBackToHome,
    this.onOpenSchedule,
    this.onOpenAttendance,
    this.onOpenNotifications,
    this.onLogout,
  });

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  StudentController get store => studentOf(context, watch: false);
  StudentProfileData get _profile {
    final p = store.profile;
    return StudentProfileData(
      fullName: p['fullName'],
      studentCode: p['mssv'],
      programType: '—',
      cohort: '—',
      attendanceRate: store.rate,
      examEligibility: '—',
      accumulatedCredits: '—',
      email: p['email'] ?? '—',
      faculty: p['facultyName'] ?? '—',
      major: '—',
      className: p['className'] ?? '—',
      advisorName: '—',
      phone: p['phoneNumber'] ?? '—',
      address: '—',
      bioNote: '—',
    );
  }

  void _openEditProfileScreen() => showMessage(
    context,
    'Hồ sơ do nhà trường quản lý. Vui lòng liên hệ phòng đào tạo để cập nhật.',
  );

  void _showInfoSheet(
    String title,
    List<(String, String)> rows, {
    String? note,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: SaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            ...rows.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.$1,
                      style: const TextStyle(
                        fontSize: 13,
                        color: SaColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        item.$2,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: SaColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SaColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: SaColors.border),
                ),
                child: Text(
                  note,
                  style: const TextStyle(
                    fontSize: 12,
                    color: SaColors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openDigitalStudentId() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentDigitalIdScreen(
          profile: _profile,
          onBackToHome: widget.onBackToHome,
          onOpenSchedule: widget.onOpenSchedule,
          onOpenAttendance: widget.onOpenAttendance,
        ),
      ),
    );
  }

  void _openAdvisorInfo() {
    _showInfoSheet(
      'Cố vấn học tập',
      [
        ('Cố vấn học tập:', _profile.advisorName),
        ('Lớp quản lý:', '${_profile.className} • Khóa ${_profile.cohort}'),
      ],
      note:
          'Liên hệ cố vấn học tập khi cần tư vấn chuyên cần, học vụ hoặc xin nghỉ dài ngày.',
    );
  }

  Future<void> _openBiometricAndDevices() async {
    try {
      final devices = await store.faceDevices();
      if (!mounted) return;
      _showInfoSheet(
        'Xác thực sinh trắc học & Thiết bị',
        [
          (
            'Đã liên kết:',
            devices.where((d) => d['isActive'] == true).length.toString(),
          ),
          (
            'Đã thu hồi:',
            devices.where((d) => d['isActive'] == false).length.toString(),
          ),
        ],
        note: 'Danh sách thiết bị thuộc tài khoản đang đăng nhập.',
      );
    } catch (e) {
      if (mounted) showMessage(context, displayError(e));
    }
  }

  Future<void> _refreshSchoolData() async {
    final controller = store;
    await controller.refresh();
    if (mounted && controller.error == null && !controller.loading) {
      showMessage(context, 'Đã tải lại lịch học và dữ liệu điểm danh.');
    }
  }

  void _openTechnicalSupport() => showMessage(
    context,
    'Liên hệ bộ phận đào tạo của trường, kèm mã sinh viên và thời điểm xảy ra lỗi.',
  );

  Future<void> _openForgotPassword() async {
    try {
      final msg = await AuthApiService().forgotPassword(
        role: store.session.role,
        schoolCode: store.school.code,
        identifier: store.session.user.code,
      );
      if (mounted) showMessage(context, msg);
    } catch (e) {
      if (mounted) showMessage(context, displayError(e));
    }
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: SaColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Đăng xuất tài khoản',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: SaColors.textPrimary,
          ),
        ),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất khỏi phiên làm việc hiện tại?',
          style: TextStyle(fontSize: 13, color: SaColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              if (widget.onLogout != null) {
                widget.onLogout!.call();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã đăng xuất tài khoản.')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: SaColors.logoutFg),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  void _openAttendanceStats() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentAttendanceStatsScreen(
          onBackToHome: widget.onBackToHome,
          onOpenSchedule: widget.onOpenSchedule,
          onOpenAttendance: widget.onOpenAttendance,
          onOpenProfile: () => Navigator.maybePop(context),
          onOpenNotifications: widget.onOpenNotifications,
        ),
      ),
    );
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
                        _buildHeader(),
                        Transform.translate(
                          offset: const Offset(0, -34),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildProfileHeroCard(),
                                const SizedBox(height: 14),
                                _buildStudentInfoCard(),
                                const SizedBox(height: 14),
                                _buildUtilitiesAndSettingsCard(),
                                const SizedBox(height: 14),
                                _buildAccountActionsCard(),
                                const SizedBox(height: 16),
                                const Center(
                                  child: Text(
                                    'Smart Attendance',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: SaColors.textSecondary,
                                    ),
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
      padding: const EdgeInsets.fromLTRB(16, 42, 16, 56),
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
              'Hồ sơ sinh viên',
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
              onTap: _openEditProfileScreen,
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(Icons.edit_outlined, color: Colors.white, size: 19),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onOpenNotifications,
              child: SizedBox(
                width: 38,
                height: 38,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                    if (store.unread > 0)
                      Positioned(
                        top: 8,
                        right: 9,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: SaColors.logoutFg,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: SaColors.primary,
                              width: 1.5,
                            ),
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

  Widget _buildProfileHeroCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: SaColors.primarySoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: SaColors.surface, width: 3),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 36,
                  color: SaColors.primary,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: SaColors.successText,
                    shape: BoxShape.circle,
                    border: Border.all(color: SaColors.surface, width: 2),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  _profile.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: SaColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: SaColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _profile.programType,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SaColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'MSSV: ${_profile.studentCode} • Lớp: ${_profile.className}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SaColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Khoa ${_profile.faculty} • ${_profile.cohort}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: SaColors.textSecondary),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: SaColors.border),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _openAttendanceStats,
                    child: _QuickStatCell(
                      value: _profile.attendanceRate,
                      valueColor: SaColors.successText,
                      label: 'Chuyên cần HK2',
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, color: SaColors.border),
                Expanded(
                  child: _QuickStatCell(
                    value: _profile.examEligibility,
                    valueColor: SaColors.primary,
                    label: 'Điều kiện thi',
                  ),
                ),
                const VerticalDivider(width: 1, color: SaColors.border),
                Expanded(
                  child: _QuickStatCell(
                    value: _profile.accumulatedCredits,
                    valueColor: SaColors.textPrimary,
                    label: 'Tích lũy TC',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'THÔNG TIN SINH VIÊN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: SaColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          _InfoTwoColRow(label: 'Email trường', value: _profile.email),
          const Divider(height: 22, color: SaColors.border),
          _InfoTwoColRow(label: 'Khoa', value: _profile.faculty),
          const Divider(height: 22, color: SaColors.border),
          _InfoTwoColRow(label: 'Ngành', value: _profile.major),
          const Divider(height: 22, color: SaColors.border),
          _InfoTwoColRow(
            label: 'Lớp quản lý',
            value: '${_profile.className} (${_profile.cohort})',
          ),
        ],
      ),
    );
  }

  Widget _buildUtilitiesAndSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'TIỆN ÍCH & CÀI ĐẶT',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: SaColors.textSecondary,
              ),
            ),
          ),
          _SettingTile(
            icon: Icons.badge_outlined,
            iconBg: SaColors.primarySoft,
            iconColor: SaColors.primary,
            title: 'Thẻ sinh viên điện tử',
            subtitle: 'Xác thực danh tính & MSSV',
            trailingBadge: 'Hợp lệ',
            trailingBadgeBg: SaColors.successBg,
            trailingBadgeColor: SaColors.successText,
            onTap: _openDigitalStudentId,
          ),
          const Divider(height: 1, indent: 62, color: SaColors.border),
          _SettingTile(
            icon: Icons.support_agent_outlined,
            iconBg: const Color(0xFFDCFCE7),
            iconColor: SaColors.successText,
            title: 'Cố vấn học tập',
            subtitle: '${_profile.advisorName} • Lớp ${_profile.className}',
            onTap: _openAdvisorInfo,
          ),
          const Divider(height: 1, indent: 62, color: SaColors.border),
          _SettingTile(
            icon: Icons.verified_user_outlined,
            iconBg: const Color(0xFFDCFCE7),
            iconColor: SaColors.successText,
            title: 'Xác thực sinh trắc học / Thiết bị',
            subtitle: 'Xem thiết bị liên kết với tài khoản',
            onTap: _openBiometricAndDevices,
          ),
          const Divider(height: 1, indent: 62, color: SaColors.border),
          _SettingTile(
            icon: Icons.laptop_mac_outlined,
            iconBg: const Color(0xFFFEF3C7),
            iconColor: const Color(0xFFD97706),
            title: 'Đồng bộ dữ liệu ${store.school.code}',
            subtitle: 'Lịch học & điểm danh',
            trailingBadge: store.error == null ? 'Đã tải' : 'Thử lại',
            trailingBadgeBg: SaColors.successBg,
            trailingBadgeColor: SaColors.successText,
            onTap: _refreshSchoolData,
          ),
          const Divider(height: 1, indent: 62, color: SaColors.border),
          _SettingTile(
            icon: Icons.notifications_none_rounded,
            iconBg: SaColors.primarySoft,
            iconColor: SaColors.primary,
            title: 'Thông báo',
            subtitle: 'Ca học, mở điểm danh & duyệt đơn',
            onTap: () => widget.onOpenNotifications?.call(),
          ),
          const Divider(height: 1, indent: 62, color: SaColors.border),
          _SettingTile(
            icon: Icons.help_outline_rounded,
            iconBg: const Color(0xFFF3E8FF),
            iconColor: const Color(0xFF7E22CE),
            title: 'Trợ giúp & Hỗ trợ kỹ thuật',
            subtitle: 'Hướng dẫn & báo lỗi điểm danh',
            onTap: _openTechnicalSupport,
          ),
        ],
      ),
    );
  }

  Widget _buildAccountActionsCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: SaColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SaColors.border),
          ),
          child: _SettingTile(
            icon: Icons.lock_reset_rounded,
            iconBg: SaColors.background,
            iconColor: SaColors.textPrimary,
            title: 'Quên mật khẩu',
            subtitle: 'Đặt lại mật khẩu tài khoản SSO',
            onTap: _openForgotPassword,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 48,
          child: TextButton.icon(
            onPressed: _confirmLogout,
            style: TextButton.styleFrom(
              backgroundColor: SaColors.logoutBg,
              foregroundColor: SaColors.logoutFg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.logout_rounded, size: 19),
            label: const Text(
              'Đăng xuất tài khoản',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    const currentTab = 3;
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
              final active = currentTab == index;
              final item = items[index];
              final color = active ? SaColors.primary : SaColors.textSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (index == 0) widget.onBackToHome?.call();
                    if (index == 1) widget.onOpenSchedule?.call();
                    if (index == 2) widget.onOpenAttendance?.call();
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

class _QuickStatCell extends StatelessWidget {
  final String value;
  final Color valueColor;
  final String label;

  const _QuickStatCell({
    required this.value,
    required this.valueColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: SaColors.textSecondary),
        ),
      ],
    );
  }
}

class _InfoTwoColRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTwoColRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: SaColors.textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: SaColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final String? trailingBadge;
  final Color? trailingBadgeBg;
  final Color? trailingBadgeColor;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailingBadge,
    this.trailingBadgeBg,
    this.trailingBadgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: SaColors.textPrimary,
              ),
            ),
          ),
          if (trailingBadge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: trailingBadgeBg ?? SaColors.successBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                trailingBadge!,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: trailingBadgeColor ?? SaColors.successText,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: subtitle != null
          ? Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: SaColors.textSecondary,
                ),
              ),
            )
          : null,
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: SaColors.textSecondary,
        size: 20,
      ),
      onTap: onTap,
    );
  }
}
