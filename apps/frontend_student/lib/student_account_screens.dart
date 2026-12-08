import 'package:flutter/material.dart';
import 'sa_theme.dart';
import 'student_profile_screen.dart';

class StudentForgotPasswordScreen extends StatefulWidget {
  final StudentProfileData? profile;
  final String? initialIdentifier;
  final String? initialContact;
  final VoidCallback? onBackToHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenProfile;

  const StudentForgotPasswordScreen({
    super.key,
    this.profile,
    this.initialIdentifier,
    this.initialContact,
    this.onBackToHome,
    this.onOpenSchedule,
    this.onOpenAttendance,
    this.onOpenProfile,
  });

  @override
  State<StudentForgotPasswordScreen> createState() =>
      _StudentForgotPasswordScreenState();
}

class _StudentForgotPasswordScreenState
    extends State<StudentForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _contactController;
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _otpSent = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _statusMessage;

  String _resolveRegisteredContact() {
    for (final candidate in [widget.initialContact, widget.initialIdentifier]) {
      if (candidate != null && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }

    final dynamic p = widget.profile;
    if (p != null) {
      for (final getter in [
        () => p.phone,
        () => p.phoneNumber,
        () => p.email,
      ]) {
        try {
          final val = getter();
          if (val != null && val.toString().trim().isNotEmpty) {
            return val.toString().trim();
          }
        } catch (_) {}
      }
    }

    return '0912345678';
  }

  bool _isValidPhoneOrEmail(String value) {
    final trimmed = value.trim();
    final phoneRegex = RegExp(r'^(0|\+84)[0-9]{8,10}$');
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return phoneRegex.hasMatch(trimmed) || emailRegex.hasMatch(trimmed);
  }

  @override
  void initState() {
    super.initState();
    _contactController = TextEditingController(
      text: _resolveRegisteredContact(),
    );
  }

  @override
  void dispose() {
    _contactController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    final contact = _contactController.text.trim();
    if (!_isValidPhoneOrEmail(contact)) {
      setState(() {
        _statusMessage =
            'Vui lòng nhập số điện thoại hoặc email đã đăng ký với trường.';
      });
      return;
    }

    final isPhone = !contact.contains('@');
    setState(() {
      _otpSent = true;
      _otpController.text = '482910';
      _statusMessage = isPhone
          ? 'Đã gửi mã OTP 6 số qua SMS tới số $contact.'
          : 'Đã gửi mã OTP 6 số tới email đã đăng ký $contact.';
    });
  }

  void _submitReset() {
    if (!_formKey.currentState!.validate()) return;
    if (!_otpSent) {
      _sendOtp();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã đặt lại mật khẩu tài khoản sinh viên thành công.'),
      ),
    );
    Navigator.maybePop(context);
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
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(context),
                        Transform.translate(
                          offset: const Offset(0, -18),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: _buildFormCard(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildBottomNav(context),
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
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 34),
      decoration: const BoxDecoration(
        color: SaColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.maybePop(context),
              child: const SizedBox(
                width: 36,
                height: 36,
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
              'Quên mật khẩu',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SaColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Xác minh thông tin đã đăng ký',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: SaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Nhập số điện thoại hoặc email đã đăng ký với trường để nhận mã OTP đặt lại mật khẩu.',
              style: TextStyle(
                fontSize: 12,
                color: SaColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _contactController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Số điện thoại hoặc Email đã đăng ký',
                      prefixIcon: Icon(Icons.verified_user_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nhập SĐT hoặc email đã đăng ký';
                      }
                      if (!_isValidPhoneOrEmail(value)) {
                        return 'SĐT hoặc email chưa đúng định dạng';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: _sendOtp,
                    child: Text(_otpSent ? 'Gửi lại' : 'Gửi OTP'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Mã xác thực OTP (6 số)',
                counterText: '',
              ),
              validator: (value) {
                if (value == null || value.trim().length != 6) {
                  return 'Nhập đủ 6 chữ số OTP';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _newPasswordController,
              obscureText: _obscureNew,
              decoration: InputDecoration(
                labelText: 'Mật khẩu mới',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  icon: Icon(
                    _obscureNew
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Mật khẩu tối thiểu 6 ký tự';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirm,
              decoration: InputDecoration(
                labelText: 'Xác nhận mật khẩu mới',
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: (value) {
                if (value != _newPasswordController.text) {
                  return 'Mật khẩu xác nhận không khớp';
                }
                return null;
              },
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: SaColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _statusMessage!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: SaColors.primary,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submitReset,
              child: const Text('Xác nhận đặt lại mật khẩu'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    const currentTab = 3;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, 'Trang chủ'),
      (Icons.calendar_today_outlined, Icons.calendar_today_rounded, 'Lịch học'),
      (
        Icons.qr_code_scanner_outlined,
        Icons.qr_code_scanner_rounded,
        'Điểm danh'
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
                    if (index == 3) {
                      if (widget.onOpenProfile != null) {
                        widget.onOpenProfile!.call();
                      } else {
                        Navigator.maybePop(context);
                      }
                    }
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

class StudentDigitalIdScreen extends StatefulWidget {
  final StudentProfileData profile;
  final VoidCallback? onBackToHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenProfile;

  const StudentDigitalIdScreen({
    super.key,
    required this.profile,
    this.onBackToHome,
    this.onOpenSchedule,
    this.onOpenAttendance,
    this.onOpenProfile,
  });

  @override
  State<StudentDigitalIdScreen> createState() => _StudentDigitalIdScreenState();
}

class _StudentDigitalIdScreenState extends State<StudentDigitalIdScreen> {
  late String _cardCode;

  String _resolveStudentCode(dynamic p) {
    for (final getter in [
      () => p.studentId,
      () => p.mssv,
      () => p.studentCode,
    ]) {
      try {
        final v = getter();
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      } catch (_) {}
    }
    return '123456';
  }

  String _resolveClassCode(dynamic p) {
    for (final getter in [
      () => p.classCode,
      () => p.className,
      () => p.groupName,
    ]) {
      try {
        final v = getter();
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      } catch (_) {}
    }
    return '65KD1';
  }

  String _resolveCardStatus(dynamic p) {
    try {
      final v = p.cardStatus;
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString().trim();
      }
    } catch (_) {}
    return 'Đang hiệu lực';
  }

  @override
  void initState() {
    super.initState();
    _cardCode = 'HUCE-${_resolveStudentCode(widget.profile)}-V3';
  }

  void _refreshCardCode() {
    final suffix = (DateTime.now().second % 89) + 10;
    setState(() {
      _cardCode = 'HUCE-${_resolveStudentCode(widget.profile)}-V$suffix';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã làm mới mã thẻ sinh viên điện tử.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;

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
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(context),
                        Transform.translate(
                          offset: const Offset(0, -18),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: _buildDigitalCard(p),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildBottomNav(context),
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
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 34),
      decoration: const BoxDecoration(
        color: SaColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.maybePop(context),
              child: const SizedBox(
                width: 36,
                height: 36,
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
              'Thẻ sinh viên điện tử',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Hợp lệ',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDigitalCard(StudentProfileData p) {
    final studentCode = _resolveStudentCode(p);
    final classCode = _resolveClassCode(p);
    final cardStatus = _resolveCardStatus(p);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: SaColors.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 36,
                  color: SaColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.fullName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: SaColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'MSSV: $studentCode • Lớp $classCode',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: SaColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${p.major} • ${p.cohort}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: SaColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: SaColors.border),
          const SizedBox(height: 14),
          _buildInfoRow('Mã thẻ', _cardCode),
          const SizedBox(height: 10),
          _buildInfoRow('Khoa', p.faculty),
          const SizedBox(height: 10),
          _buildInfoRow('Ngành', p.major),
          const SizedBox(height: 10),
          _buildInfoRow('Lớp quản lý', '$classCode (${p.cohort})'),
          const SizedBox(height: 10),
          _buildInfoRow('Tình trạng thẻ', cardStatus),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _refreshCardCode,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Làm mới mã thẻ'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: SaColors.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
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

  Widget _buildBottomNav(BuildContext context) {
    const currentTab = 3;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, 'Trang chủ'),
      (Icons.calendar_today_outlined, Icons.calendar_today_rounded, 'Lịch học'),
      (
        Icons.qr_code_scanner_outlined,
        Icons.qr_code_scanner_rounded,
        'Điểm danh'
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
                    if (index == 3) {
                      if (widget.onOpenProfile != null) {
                        widget.onOpenProfile!.call();
                      } else {
                        Navigator.maybePop(context);
                      }
                    }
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