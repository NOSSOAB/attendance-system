import 'lecturer_controller.dart';
import '../portal_scope.dart';
import '../../core/api/auth_api_service.dart';
import 'package:flutter/material.dart';
import 'lecturer_home_screen.dart';

class LecturerProfileData {
  String fullName;
  final String lecturerCode;
  String employmentType;
  String academicTitle;
  String email;
  String faculty;
  String department;
  String office;
  String cardStatus;
  String attendanceRate;
  int courseCount;
  int weeklySessions;

  LecturerProfileData({
    required this.fullName,
    required this.lecturerCode,
    required this.employmentType,
    required this.academicTitle,
    required this.email,
    required this.faculty,
    required this.department,
    required this.office,
    this.cardStatus = 'Đang hiệu lực',
    required this.attendanceRate,
    required this.courseCount,
    required this.weeklySessions,
  });

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[parts.length - 2][0]}${parts.last[0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'GV';
  }
}

class LecturerProfileScreen extends StatefulWidget {
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenStats;
  final VoidCallback? onLogout;

  const LecturerProfileScreen({
    super.key,
    this.onOpenHome,
    this.onOpenSchedule,
    this.onOpenAttendance,
    this.onOpenNotifications,
    this.onOpenStats,
    this.onLogout,
  });

  @override
  State<LecturerProfileScreen> createState() => _LecturerProfileScreenState();
}

class _LecturerProfileScreenState extends State<LecturerProfileScreen> {
  LecturerController get store => lecturerOf(context, watch: false);
  LecturerProfileData get _profile => LecturerProfileData(
    fullName: store.profile['fullName'],
    lecturerCode: store.profile['lecturerCode'],
    employmentType: 'Giảng viên',
    academicTitle: '—',
    email: store.profile['email'] ?? '—',
    faculty: store.profile['faculty'] ?? '—',
    department: store.profile['school'] ?? '—',
    office: '—',
    cardStatus: 'Đã đăng nhập',
    attendanceRate: store.rate,
    courseCount: store.classes.length,
    weeklySessions: store.calendar
        .where(
          (e) =>
              DateTime.parse(
                        e['date'],
                      ).difference(DateTime.parse(dayKey(schoolNow()))).inDays +
                      schoolNow().weekday -
                      1 >=
                  0 &&
              DateTime.parse(
                        e['date'],
                      ).difference(DateTime.parse(dayKey(schoolNow()))).inDays +
                      schoolNow().weekday -
                      1 <
                  7,
        )
        .length,
  );
  void _openEditProfile() => showMessage(
    context,
    'Hồ sơ do nhà trường quản lý. Vui lòng liên hệ phòng đào tạo để cập nhật.',
  );

  void _openDigitalCardScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LecturerDigitalCardScreen(
          profile: _profile,
          onOpenHome: widget.onOpenHome,
          onOpenSchedule: widget.onOpenSchedule,
          onOpenAttendance: widget.onOpenAttendance,
        ),
      ),
    );
  }

  Future<void> _openForgotPasswordScreen() async {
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

  void _openBiometricSheet() => showMessage(
    context,
    'Xác thực khuôn mặt hiện áp dụng khi sinh viên điểm danh.',
  );
  Future<void> _openPortalSyncSheet() async {
    final controller = store;
    await controller.refresh();
    if (mounted && controller.error == null && !controller.loading) {
      showMessage(context, 'Đã tải lại lịch dạy và danh sách lớp.');
    }
  }

  void _openSupportSheet() => showMessage(
    context,
    'Liên hệ bộ phận đào tạo của trường, kèm mã giảng viên và thời điểm xảy ra lỗi.',
  );

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Đăng xuất tài khoản',
          style: TextStyle(
            fontFamily: 'BeVietnamPro',
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Bạn có chắc muốn đăng xuất khỏi tài khoản ${_profile.fullName} (${_profile.lecturerCode})?',
          style: const TextStyle(fontFamily: 'BeVietnamPro', fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LecturerHomeColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              if (widget.onLogout != null) {
                widget.onLogout!.call();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã đăng xuất tài khoản.')),
                );
              }
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                          offset: const Offset(0, -34),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildIdentityCard(),
                                const SizedBox(height: 16),
                                _buildSectionLabel('THÔNG TIN CÔNG TÁC'),
                                const SizedBox(height: 8),
                                _buildWorkInfoCard(),
                                const SizedBox(height: 16),
                                _buildSectionLabel('TIỆN ÍCH & CÀI ĐẶT'),
                                const SizedBox(height: 8),
                                _buildUtilitiesCard(),
                                const SizedBox(height: 16),
                                _buildAccountCard(),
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
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 56),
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
          const Expanded(
            child: Text(
              'Hồ sơ giảng viên',
              style: TextStyle(
                fontFamily: 'BeVietnamPro',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _openEditProfile,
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
              onTap:
                  widget.onOpenNotifications ??
                  () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Không có thông báo mới.')),
                  ),
              child: SizedBox(
                width: 38,
                height: 38,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    if (store.unread > 0)
                      Positioned(
                        top: 9,
                        right: 10,
                        child: Container(
                          width: 7,
                          height: 7,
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

  Widget _buildIdentityCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LecturerHomeColors.border),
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
                  color: LecturerHomeColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  _profile.initials,
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.primary,
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: LecturerHomeColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.verified_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  _profile.fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: LecturerHomeColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _profile.employmentType,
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
          const SizedBox(height: 4),
          Text(
            'Mã GV: ${_profile.lecturerCode} • ${_profile.department}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'BeVietnamPro',
              fontSize: 12,
              color: LecturerHomeColors.textSecondary,
            ),
          ),
          Text(
            'Khoa ${_profile.faculty}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'BeVietnamPro',
              fontSize: 11.5,
              color: LecturerHomeColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildStatPill(
                  _profile.attendanceRate,
                  'Chuyên cần TB',
                  LecturerHomeColors.primary,
                  onTap: widget.onOpenStats,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatPill(
                  '${_profile.courseCount} lớp',
                  'Phụ trách',
                  LecturerHomeColors.successText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatPill(
                  '${_profile.weeklySessions} ca',
                  'Ca dạy / tuần',
                  LecturerHomeColors.warningText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(
    String value,
    String label,
    Color valueColor, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: LecturerHomeColors.background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'BeVietnamPro',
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
              style: const TextStyle(
                fontFamily: 'BeVietnamPro',
                fontSize: 10.5,
                color: LecturerHomeColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'BeVietnamPro',
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: LecturerHomeColors.textSecondary,
      ),
    );
  }

  Widget _buildWorkInfoCard() {
    final rows = [
      ('Email trường', _profile.email),
      ('Khoa', _profile.faculty),
      ('Bộ môn', _profile.department),
      ('Học hàm / Học vị', _profile.academicTitle),
      ('Văn phòng bộ môn', _profile.office),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Column(
        children: List.generate(rows.length, (i) {
          final r = rows[i];
          final isLast = i == rows.length - 1;
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : const Border(
                      bottom: BorderSide(color: LecturerHomeColors.border),
                    ),
            ),
            child: Row(
              children: [
                Text(
                  r.$1,
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 12.5,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    r.$2,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: LecturerHomeColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildUtilitiesCard() {
    return Container(
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Column(
        children: [
          _buildUtilityTile(
            icon: Icons.badge_outlined,
            iconBg: LecturerHomeColors.primarySoft,
            iconColor: LecturerHomeColors.primary,
            title: 'Thẻ giảng viên điện tử',
            subtitle: 'Xác thực danh tính & Mã GV',
            badge: _profile.cardStatus,
            badgeBg: LecturerHomeColors.successBg,
            badgeColor: LecturerHomeColors.successText,
            onTap: _openDigitalCardScreen,
          ),
          const Divider(
            height: 1,
            indent: 62,
            color: LecturerHomeColors.border,
          ),
          _buildUtilityTile(
            icon: Icons.verified_user_outlined,
            iconBg: LecturerHomeColors.successBg,
            iconColor: LecturerHomeColors.successText,
            title: 'Xác thực sinh trắc học / Thiết bị',
            subtitle: 'Thông tin xác thực điểm danh',
            onTap: _openBiometricSheet,
          ),
          const Divider(
            height: 1,
            indent: 62,
            color: LecturerHomeColors.border,
          ),
          _buildUtilityTile(
            icon: Icons.sync_rounded,
            iconBg: LecturerHomeColors.successBg,
            iconColor: LecturerHomeColors.successText,
            title: 'Đồng bộ dữ liệu ${store.school.code}',
            subtitle: 'TKB, Lịch dạy & Danh sách lớp HP',
            badge: store.error == null ? 'Đã tải' : 'Thử lại',
            badgeBg: LecturerHomeColors.successBg,
            badgeColor: LecturerHomeColors.successText,
            onTap: _openPortalSyncSheet,
          ),
          const Divider(
            height: 1,
            indent: 62,
            color: LecturerHomeColors.border,
          ),
          _buildUtilityTile(
            icon: Icons.notifications_none_rounded,
            iconBg: LecturerHomeColors.warningBg,
            iconColor: LecturerHomeColors.warningText,
            title: 'Thông báo',
            subtitle: 'Ca dạy, đơn nghỉ/tới muộn & duyệt đơn',
            onTap: () => widget.onOpenNotifications?.call(),
          ),
          const Divider(
            height: 1,
            indent: 62,
            color: LecturerHomeColors.border,
          ),
          _buildUtilityTile(
            icon: Icons.help_outline_rounded,
            iconBg: LecturerHomeColors.subtleBox,
            iconColor: LecturerHomeColors.textPrimary,
            title: 'Trợ giúp & Hỗ trợ kỹ thuật',
            subtitle: 'Hướng dẫn & liên hệ hỗ trợ',
            onTap: _openSupportSheet,
          ),
          const Divider(
            height: 1,
            indent: 62,
            color: LecturerHomeColors.border,
          ),
          _buildUtilityTile(
            icon: Icons.lock_reset_rounded,
            iconBg: LecturerHomeColors.primarySoft,
            iconColor: LecturerHomeColors.primary,
            title: 'Quên mật khẩu',
            subtitle: 'Đặt lại mật khẩu tài khoản SSO',
            onTap: _openForgotPasswordScreen,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildUtilityTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? badge,
    Color? badgeBg,
    Color? badgeColor,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return InkWell(
      borderRadius: isLast
          ? const BorderRadius.vertical(bottom: Radius.circular(18))
          : BorderRadius.zero,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: LecturerHomeColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 11.5,
                      color: LecturerHomeColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg ?? LecturerHomeColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: badgeColor ?? LecturerHomeColors.primary,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              color: LecturerHomeColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            backgroundColor: LecturerHomeColors.dangerBg.withValues(
              alpha: 0.45,
            ),
            foregroundColor: LecturerHomeColors.dangerText,
            side: const BorderSide(color: LecturerHomeColors.dangerBg),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: _confirmLogout,
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: const Text(
            'Đăng xuất tài khoản',
            style: TextStyle(
              fontFamily: 'BeVietnamPro',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Smart Attendance',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'BeVietnamPro',
            fontSize: 11,
            color: LecturerHomeColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    const currentTab = 3;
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

class LecturerDigitalCardScreen extends StatelessWidget {
  final LecturerProfileData profile;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;

  const LecturerDigitalCardScreen({
    super.key,
    required this.profile,
    this.onOpenHome,
    this.onOpenSchedule,
    this.onOpenAttendance,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LecturerHomeColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            color: LecturerHomeColors.background,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 36, 16, 22),
                  decoration: const BoxDecoration(
                    color: LecturerHomeColors.primary,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).pop(),
                          child: const SizedBox(
                            width: 36,
                            height: 36,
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
                        child: Text(
                          'Thẻ giảng viên điện tử',
                          style: TextStyle(
                            fontFamily: 'BeVietnamPro',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Hợp lệ',
                          style: TextStyle(
                            fontFamily: 'BeVietnamPro',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: LecturerHomeColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: LecturerHomeColors.border),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: LecturerHomeColors.primarySoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              profile.initials,
                              style: const TextStyle(
                                fontFamily: 'BeVietnamPro',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: LecturerHomeColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            profile.fullName,
                            style: const TextStyle(
                              fontFamily: 'BeVietnamPro',
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: LecturerHomeColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Mã GV: ${profile.lecturerCode} • ${profile.employmentType}',
                            style: const TextStyle(
                              fontFamily: 'BeVietnamPro',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: LecturerHomeColors.textSecondary,
                            ),
                          ),
                          Text(
                            profile.academicTitle,
                            style: const TextStyle(
                              fontFamily: 'BeVietnamPro',
                              fontSize: 11.5,
                              color: LecturerHomeColors.textSecondary,
                            ),
                          ),
                          const Divider(
                            height: 24,
                            color: LecturerHomeColors.border,
                          ),
                          _infoRow('Khoa', profile.faculty),
                          _infoRow('Bộ môn', profile.department),
                          _infoRow('Văn phòng', profile.office),
                          _infoRow(
                            'Tình trạng thẻ',
                            profile.cardStatus,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildNav(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'BeVietnamPro',
                fontSize: 12.5,
                color: LecturerHomeColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'BeVietnamPro',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: LecturerHomeColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNav(BuildContext context) {
    const currentTab = 3;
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
                    if (index == 0) onOpenHome?.call();
                    if (index == 1) onOpenSchedule?.call();
                    if (index == 2) onOpenAttendance?.call();
                    if (index == 3) Navigator.of(context).pop();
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
