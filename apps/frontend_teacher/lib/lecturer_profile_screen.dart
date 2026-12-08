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
  bool biometricEnabled;
  bool portalSynced;
  bool notificationsEnabled;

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
    this.biometricEnabled = true,
    this.portalSynced = true,
    this.notificationsEnabled = true,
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
  final LecturerProfileData _profile = LecturerProfileData(
    fullName: 'TS. Trần Văn Nam',
    lecturerCode: 'GV0842',
    employmentType: 'Cơ hữu',
    academicTitle: 'Tiến sĩ • Giảng viên chính',
    email: 'nam.tv@huce.edu.vn',
    faculty: 'XD Dân dụng & Công nghiệp',
    department: 'Bộ môn Kết cấu Công trình',
    office: 'Phòng 408-H1 • Nhà H1',
    cardStatus: 'Đang hiệu lực',
    attendanceRate: '96.4%',
    courseCount: 3,
    weeklySessions: 12,
  );

  void _openEditProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LecturerEditProfileScreen(
          profile: _profile,
          onSaved: () => setState(() {}),
        ),
      ),
    );
  }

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

  void _openForgotPasswordScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LecturerForgotPasswordScreen(
          email: _profile.email,
          onOpenHome: widget.onOpenHome,
          onOpenSchedule: widget.onOpenSchedule,
          onOpenAttendance: widget.onOpenAttendance,
        ),
      ),
    );
  }

  void _openBiometricSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LecturerHomeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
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
                  const SizedBox(height: 14),
                  const Text(
                    'Xác thực sinh trắc học & Thiết bị',
                    style: TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: LecturerHomeColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: LecturerHomeColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: LecturerHomeColors.border),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bật xác thực khuôn mặt / sinh trắc học',
                                style: TextStyle(
                                  fontFamily: 'Be Vietnam Pro',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: LecturerHomeColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Dùng cho xác nhận mở/chốt ca điểm danh',
                                style: TextStyle(
                                  fontFamily: 'Be Vietnam Pro',
                                  fontSize: 11.5,
                                  color: LecturerHomeColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _profile.biometricEnabled,
                          activeColor: LecturerHomeColors.primary,
                          onChanged: (v) {
                            setState(() => _profile.biometricEnabled = v);
                            setSheetState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: LecturerHomeColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: LecturerHomeColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.phone_android_rounded,
                          color: LecturerHomeColors.primary,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Thiết bị chính hiện tại • Đang hoạt động',
                            style: TextStyle(
                              fontFamily: 'Be Vietnam Pro',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: LecturerHomeColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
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

  void _openPortalSyncSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LecturerHomeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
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
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Đồng bộ cổng thông tin HUCE',
                    style: TextStyle(
                      fontFamily: 'Be Vietnam Pro',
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
                      color: LecturerHomeColors.successBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Đã kết nối',
                      style: TextStyle(
                        fontFamily: 'Be Vietnam Pro',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: LecturerHomeColors.successText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: LecturerHomeColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: LecturerHomeColors.border),
                ),
                child: const Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Học kỳ đồng bộ',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 12.5,
                            color: LecturerHomeColors.textSecondary,
                          ),
                        ),
                        Text(
                          'Học kỳ 2 (2025 - 2026)',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: LecturerHomeColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Nguồn dữ liệu',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 12.5,
                            color: LecturerHomeColors.textSecondary,
                          ),
                        ),
                        Text(
                          'Lịch dạy, Lớp HP, Danh sách SV',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: LecturerHomeColors.textPrimary,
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
                  minimumSize: const Size.fromHeight(44),
                  backgroundColor: LecturerHomeColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  setState(() => _profile.portalSynced = true);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Đã đồng bộ lịch dạy và danh sách lớp học phần.',
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Đồng bộ ngay',
                  style: TextStyle(
                    fontFamily: 'Be Vietnam Pro',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openNotificationSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LecturerHomeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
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
                  const SizedBox(height: 14),
                  const Text(
                    'Cài đặt thông báo',
                    style: TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: LecturerHomeColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: LecturerHomeColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: LecturerHomeColors.border),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Thông báo đơn nghỉ / tới muộn & ca dạy',
                                style: TextStyle(
                                  fontFamily: 'Be Vietnam Pro',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: LecturerHomeColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Nhận thông báo khi có đơn mới hoặc nhắc ca dạy',
                                style: TextStyle(
                                  fontFamily: 'Be Vietnam Pro',
                                  fontSize: 11.5,
                                  color: LecturerHomeColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _profile.notificationsEnabled,
                          activeColor: LecturerHomeColors.primary,
                          onChanged: (v) {
                            setState(() => _profile.notificationsEnabled = v);
                            setSheetState(() {});
                          },
                        ),
                      ],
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

  void _openSupportSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LecturerHomeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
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
              const SizedBox(height: 14),
              const Text(
                'Trợ giúp & Hỗ trợ kỹ thuật',
                style: TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: LecturerHomeColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: LecturerHomeColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: LecturerHomeColors.border),
                ),
                child: const Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Đơn vị hỗ trợ',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 12.5,
                            color: LecturerHomeColors.textSecondary,
                          ),
                        ),
                        Text(
                          'Trung tâm CNTT & Hỗ trợ HUCE',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: LecturerHomeColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Email hỗ trợ',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 12.5,
                            color: LecturerHomeColors.textSecondary,
                          ),
                        ),
                        Text(
                          'hotro.sa@huce.edu.vn',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: LecturerHomeColors.primary,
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

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Đăng xuất tài khoản',
          style: TextStyle(
            fontFamily: 'Be Vietnam Pro',
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Bạn có chắc muốn đăng xuất khỏi tài khoản ${_profile.fullName} (${_profile.lecturerCode})?',
          style: const TextStyle(fontFamily: 'Be Vietnam Pro', fontSize: 13),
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
                fontFamily: 'Be Vietnam Pro',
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
                child: Icon(
                  Icons.edit_outlined,
                  color: Colors.white,
                  size: 19,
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
              onTap: widget.onOpenNotifications ??
                  () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Không có thông báo mới.'),
                        ),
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
                    fontFamily: 'Be Vietnam Pro',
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
              Text(
                _profile.fullName,
                style: const TextStyle(
                  fontFamily: 'Be Vietnam Pro',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: LecturerHomeColors.textPrimary,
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
                    fontFamily: 'Be Vietnam Pro',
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
              fontFamily: 'Be Vietnam Pro',
              fontSize: 12,
              color: LecturerHomeColors.textSecondary,
            ),
          ),
          Text(
            'Khoa ${_profile.faculty}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Be Vietnam Pro',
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
                fontFamily: 'Be Vietnam Pro',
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
                fontFamily: 'Be Vietnam Pro',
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
        fontFamily: 'Be Vietnam Pro',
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
                    fontFamily: 'Be Vietnam Pro',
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
                      fontFamily: 'Be Vietnam Pro',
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
          const Divider(height: 1, indent: 62, color: LecturerHomeColors.border),
          _buildUtilityTile(
            icon: Icons.verified_user_outlined,
            iconBg: LecturerHomeColors.successBg,
            iconColor: LecturerHomeColors.successText,
            title: 'Xác thực sinh trắc học / Thiết bị',
            subtitle: _profile.biometricEnabled
                ? 'Khuôn mặt & thiết bị đã liên kết'
                : 'Đang tắt • Quản lý thiết bị',
            onTap: _openBiometricSheet,
          ),
          const Divider(height: 1, indent: 62, color: LecturerHomeColors.border),
          _buildUtilityTile(
            icon: Icons.sync_rounded,
            iconBg: LecturerHomeColors.successBg,
            iconColor: LecturerHomeColors.successText,
            title: 'Đồng bộ Cổng thông tin HUCE',
            subtitle: 'TKB, Lịch dạy & Danh sách lớp HP',
            badge: _profile.portalSynced ? 'Đã kết nối' : 'Chưa đồng bộ',
            badgeBg: LecturerHomeColors.successBg,
            badgeColor: LecturerHomeColors.successText,
            onTap: _openPortalSyncSheet,
          ),
          const Divider(height: 1, indent: 62, color: LecturerHomeColors.border),
          _buildUtilityTile(
            icon: Icons.notifications_none_rounded,
            iconBg: LecturerHomeColors.warningBg,
            iconColor: LecturerHomeColors.warningText,
            title: 'Cài đặt thông báo',
            subtitle: 'Ca dạy, đơn nghỉ/tới muộn & duyệt đơn',
            onTap: _openNotificationSettingsSheet,
          ),
          const Divider(height: 1, indent: 62, color: LecturerHomeColors.border),
          _buildUtilityTile(
            icon: Icons.help_outline_rounded,
            iconBg: LecturerHomeColors.subtleBox,
            iconColor: LecturerHomeColors.textPrimary,
            title: 'Trợ giúp & Hỗ trợ kỹ thuật',
            subtitle: 'Hướng dẫn & liên hệ hỗ trợ',
            onTap: _openSupportSheet,
          ),
          const Divider(height: 1, indent: 62, color: LecturerHomeColors.border),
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
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: LecturerHomeColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Be Vietnam Pro',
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
                    fontFamily: 'Be Vietnam Pro',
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
            backgroundColor: LecturerHomeColors.dangerBg.withValues(alpha: 0.45),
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
              fontFamily: 'Be Vietnam Pro',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'HUCE Smart Attendance • Phiên bản 2.4.0',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Be Vietnam Pro',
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
                            fontFamily: 'Be Vietnam Pro',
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
                            fontFamily: 'Be Vietnam Pro',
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
                                fontFamily: 'Be Vietnam Pro',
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
                              fontFamily: 'Be Vietnam Pro',
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: LecturerHomeColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Mã GV: ${profile.lecturerCode} • ${profile.employmentType}',
                            style: const TextStyle(
                              fontFamily: 'Be Vietnam Pro',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: LecturerHomeColors.textSecondary,
                            ),
                          ),
                          Text(
                            profile.academicTitle,
                            style: const TextStyle(
                              fontFamily: 'Be Vietnam Pro',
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
                fontFamily: 'Be Vietnam Pro',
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
                fontFamily: 'Be Vietnam Pro',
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

class LecturerForgotPasswordScreen extends StatefulWidget {
  final String email;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;

  const LecturerForgotPasswordScreen({
    super.key,
    required this.email,
    this.onOpenHome,
    this.onOpenSchedule,
    this.onOpenAttendance,
  });

  @override
  State<LecturerForgotPasswordScreen> createState() =>
      _LecturerForgotPasswordScreenState();
}

class _LecturerForgotPasswordScreenState
    extends State<LecturerForgotPasswordScreen> {
  late final TextEditingController _emailController;
  final _otpController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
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
                          'Quên mật khẩu',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 17,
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
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: LecturerHomeColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: LecturerHomeColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Xác minh thông tin đã đăng ký',
                            style: TextStyle(
                              fontFamily: 'Be Vietnam Pro',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: LecturerHomeColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Nhập SĐT hoặc Email trường đã đăng ký để nhận mã OTP đặt lại mật khẩu.',
                            style: TextStyle(
                              fontFamily: 'Be Vietnam Pro',
                              fontSize: 12,
                              color: LecturerHomeColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _emailController,
                                  decoration: InputDecoration(
                                    labelText: 'SĐT hoặc Email trường',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(86, 48),
                                  foregroundColor: LecturerHomeColors.primary,
                                  side: const BorderSide(
                                    color: LecturerHomeColors.border,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () {
                                  _otpController.text = '482910';
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Đã gửi mã OTP 6 số (482910).',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Gửi OTP'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Mã xác thực OTP (6 số)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _newPassController,
                            obscureText: _obscureNew,
                            decoration: InputDecoration(
                              labelText: 'Mật khẩu mới',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureNew
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _obscureNew = !_obscureNew,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _confirmPassController,
                            obscureText: _obscureConfirm,
                            decoration: InputDecoration(
                              labelText: 'Xác nhận mật khẩu mới',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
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
                            onPressed: () {
                              if (_otpController.text.trim().length < 6) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Vui lòng nhập đủ mã OTP 6 số.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              if (_newPassController.text.isEmpty ||
                                  _newPassController.text !=
                                      _confirmPassController.text) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Mật khẩu xác nhận chưa khớp.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Đã đặt lại mật khẩu thành công.',
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Xác nhận đặt lại mật khẩu',
                              style: TextStyle(
                                fontFamily: 'Be Vietnam Pro',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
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
          ),
        ),
      ),
    );
  }
}

class LecturerEditProfileScreen extends StatefulWidget {
  final LecturerProfileData profile;
  final VoidCallback? onSaved;

  const LecturerEditProfileScreen({
    super.key,
    required this.profile,
    this.onSaved,
  });

  @override
  State<LecturerEditProfileScreen> createState() =>
      _LecturerEditProfileScreenState();
}

class _LecturerEditProfileScreenState extends State<LecturerEditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _titleController;
  late final TextEditingController _emailController;
  late final TextEditingController _facultyController;
  late final TextEditingController _departmentController;
  late final TextEditingController _officeController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _titleController = TextEditingController(text: widget.profile.academicTitle);
    _emailController = TextEditingController(text: widget.profile.email);
    _facultyController = TextEditingController(text: widget.profile.faculty);
    _departmentController = TextEditingController(
      text: widget.profile.department,
    );
    _officeController = TextEditingController(text: widget.profile.office);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _emailController.dispose();
    _facultyController.dispose();
    _departmentController.dispose();
    _officeController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    setState(() {
      widget.profile.fullName = _nameController.text.trim().isEmpty
          ? widget.profile.fullName
          : _nameController.text.trim();
      widget.profile.academicTitle = _titleController.text.trim();
      widget.profile.email = _emailController.text.trim();
      widget.profile.faculty = _facultyController.text.trim();
      widget.profile.department = _departmentController.text.trim();
      widget.profile.office = _officeController.text.trim();
    });
    widget.onSaved?.call();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu thay đổi hồ sơ giảng viên.')),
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
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 36, 16, 20),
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
                          'Chỉnh sửa hồ sơ',
                          style: TextStyle(
                            fontFamily: 'Be Vietnam Pro',
                            fontSize: 17,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: LecturerHomeColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: LecturerHomeColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'THÔNG TIN GIẢNG VIÊN',
                                style: TextStyle(
                                  fontFamily: 'Be Vietnam Pro',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: LecturerHomeColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                  labelText: 'Họ và tên giảng viên',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText:
                                      'Mã giảng viên (${widget.profile.lecturerCode}) - Khóa cố định',
                                  border: const OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _titleController,
                                decoration: const InputDecoration(
                                  labelText: 'Học hàm / Học vị',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: LecturerHomeColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: LecturerHomeColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'LIÊN HỆ & CÔNG TÁC',
                                style: TextStyle(
                                  fontFamily: 'Be Vietnam Pro',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: LecturerHomeColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _emailController,
                                decoration: const InputDecoration(
                                  labelText: 'Email trường',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _facultyController,
                                decoration: const InputDecoration(
                                  labelText: 'Khoa',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _departmentController,
                                decoration: const InputDecoration(
                                  labelText: 'Bộ môn',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _officeController,
                                decoration: const InputDecoration(
                                  labelText: 'Văn phòng bộ môn',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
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
                          onPressed: _saveProfile,
                          child: const Text(
                            'Lưu thay đổi hồ sơ',
                            style: TextStyle(
                              fontFamily: 'Be Vietnam Pro',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            foregroundColor: LecturerHomeColors.textSecondary,
                            side: const BorderSide(
                              color: LecturerHomeColors.border,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Hủy bỏ'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}