import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'student_controller.dart';
import '../portal_scope.dart';
import 'attendance_flow.dart';
import '../face_verification/face_verification_screen.dart';
import '../face_verification/mobile_face_verification_screen.dart';
import '../../core/api/face_auth_api_service.dart';
import 'sa_theme.dart';

class StudentAttendanceScreen extends StatefulWidget {
  final bool startImmediately;
  final VoidCallback? onBackToHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenProfile;

  const StudentAttendanceScreen({
    super.key,
    this.startImmediately = false,
    this.onBackToHome,
    this.onOpenSchedule,
    this.onOpenProfile,
  });

  @override
  State<StudentAttendanceScreen> createState() =>
      _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _scanController;
  late final AttendanceFlow _flow;
  StudentController get store => studentOf(context, watch: false);
  int _cameraGeneration = 0;
  String? _result;
  String? _completedCourse;

  CameraController? _cameraController;
  bool _isCameraReady = false;
  String? _cameraNote;

  bool _isScanning = false;
  bool _hasCheckedIn = false;
  double _progress = 0.0;
  int _stepIndex = 0;

  static const List<String> _scanSteps = [
    'Đang xác thực khuôn mặt…',
    'Đang ghi nhận điểm danh…',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _flow = AttendanceFlow(store);
  }

  bool _autoStarted = false;
  int? _previewSession;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = studentOf(context).active?.sessionId;
    if (session == _previewSession) return;
    _previewSession = session;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          session != _previewSession ||
          _isScanning ||
          _hasCheckedIn) {
        return;
      }
      if (session == null) {
        unawaited(_release());
      } else if (widget.startImmediately && !_autoStarted) {
        _autoStarted = true;
        unawaited(_startFaceVerification());
      } else {
        unawaited(_initFrontCamera());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      unawaited(_release());
    }
    if (state == AppLifecycleState.resumed && !_isScanning && !_hasCheckedIn) {
      _initFrontCamera();
    }
  }

  Future<void> _release() async {
    _cameraGeneration++;
    final old = _cameraController;
    _cameraController = null;
    _isCameraReady = false;
    if (mounted) setState(() {});
    await old?.dispose();
    await _starting;
  }

  Future<void>? _starting;
  Future<void> _initFrontCamera() =>
      _starting ??= _openCamera().whenComplete(() => _starting = null);
  Future<void> _openCamera() async {
    if (!mounted || store.active == null) return;
    if (_cameraController != null || _isScanning || _hasCheckedIn) return;
    final generation = ++_cameraGeneration;
    try {
      final cameras = await availableCameras();
      if (!mounted || generation != _cameraGeneration) return;
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _isCameraReady = false;
            _cameraNote = 'Không tìm thấy camera trên thiết bị';
          });
        }
        return;
      }

      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      try {
        await controller.initialize();
      } catch (_) {
        await controller.dispose();
        rethrow;
      }
      if (!mounted || generation != _cameraGeneration) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
        _isCameraReady = true;
        _cameraNote = null;
      });
    } on CameraException catch (e) {
      if (mounted) {
        setState(() {
          _isCameraReady = false;
          _cameraNote = e.code == 'CameraAccessDenied'
              ? 'Chưa cấp quyền camera'
              : 'Camera đang bận hoặc không khả dụng';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isCameraReady = false;
          _cameraNote = 'Chế độ xem trước camera';
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraGeneration++;
    unawaited(_flow.dispose());
    _scanController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _startFaceVerification() async {
    if (_isScanning || _hasCheckedIn) return;
    final item = store.active;
    if (item == null) {
      await store.refresh();
      return;
    }
    setState(() {
      _isScanning = true;
      _cameraNote = null;
      _stepIndex = 0;
      _progress = .05;
    });
    try {
      await _release();
      if (!mounted) return;
      final result = await _flow.submit(
        item,
        () async {
          if (!mounted) return null;
          final token = store.session.accessToken;
          if (const bool.fromEnvironment(
            'MOBILE_FACE_AUTH',
            defaultValue: true,
          )) {
            return Navigator.of(context).push<MobileFaceVerificationResult>(
              MaterialPageRoute(
                builder: (_) => MobileFaceVerificationScreen(
                  accessToken: token,
                  attendanceSessionId: item.sessionId!,
                  courseCode: item.courseCode,
                ),
              ),
            );
          }
          return Navigator.of(context).push<FaceVerificationResult>(
            MaterialPageRoute(
              builder: (_) => FaceVerificationScreen(
                accessToken: token,
                schoolCode: store.school.code,
                mssv: store.session.user.code,
                attendanceSessionId: item.sessionId!,
                courseCode: item.courseCode,
              ),
            ),
          );
        },
        (step) {
          if (mounted) {
            setState(() {
              _stepIndex = step;
              _progress = step == 0 ? .1 : .9;
            });
          }
        },
      );
      if (!mounted || result == null) return;
      setState(() {
        _hasCheckedIn = result.isAccepted;
        _completedCourse = '${item.courseName} • ${item.room}';
        _result = result.message;
        if (!_hasCheckedIn) _cameraNote = result.message;
      });
      showMessage(context, result.message);
      await store.refresh();
    } catch (e) {
      if (mounted) {
        setState(() => _cameraNote = displayError(e));
        showMessage(context, displayError(e));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _progress = _hasCheckedIn ? 1 : 0;
        });
        if (!_hasCheckedIn && store.active != null) {
          unawaited(_initFrontCamera());
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = studentOf(context).active;
    final slotText = _hasCheckedIn
        ? _completedCourse!
        : active == null
        ? 'Không có phiên đang mở'
        : '${active.courseName} • ${active.startTime} - ${active.endTime} • ${active.room}';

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
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        Transform.translate(
                          offset: const Offset(0, -22),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildCompactSessionStrip(slotText),
                                const SizedBox(height: 8),
                                _buildFaceScannerCard(),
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
              onTap: () {
                if (widget.onBackToHome != null) {
                  widget.onBackToHome!.call();
                } else {
                  Navigator.maybePop(context);
                }
              },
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
              'Điểm danh',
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
            child: Text(
              _hasCheckedIn
                  ? 'Đã ghi nhận'
                  : store.active == null
                  ? 'Chưa mở'
                  : 'Ca đang mở',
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

  Widget _buildCompactSessionStrip(String slotText) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SaColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: _hasCheckedIn ? SaColors.successBg : SaColors.primarySoft,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              _hasCheckedIn ? 'XONG' : store.active?.courseCode ?? '—',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _hasCheckedIn ? SaColors.successText : SaColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              slotText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: SaColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreviewInsideOval() {
    final controller = _cameraController;
    if (_isCameraReady &&
        controller != null &&
        controller.value.isInitialized) {
      final preview = CameraPreview(controller);
      return Transform.scale(
        scaleX: kIsWeb ? 1.0 : -1.0,
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.previewSize?.height ?? 300,
            height: controller.value.previewSize?.width ?? 370,
            child: preview,
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
        ),
      ),
      child: Center(
        child: Icon(
          _hasCheckedIn
              ? Icons.verified_user_rounded
              : Icons.face_retouching_natural_rounded,
          size: 112,
          color: _hasCheckedIn
              ? const Color(0xFF4ADE80)
              : Colors.white.withValues(alpha: 0.85),
        ),
      ),
    );
  }

  Widget _buildFaceScannerCard() {
    const double outerW = 324;
    const double outerH = 394;
    const double innerW = 304;
    const double innerH = 374;

    final ringColor = _hasCheckedIn
        ? SaColors.successText
        : _isScanning
        ? SaColors.primary
        : SaColors.primary.withValues(alpha: 0.45);

    final statusTitle = _hasCheckedIn
        ? 'Xác thực thành công'
        : _isScanning
        ? _scanSteps[_stepIndex]
        : 'Đặt khuôn mặt vừa khung hình bầu dục';

    final statusSub = _hasCheckedIn
        ? _result!
        : _cameraNote ??
              (_isScanning
                  ? 'Giữ điện thoại ngang tầm mắt và đủ ánh sáng'
                  : 'Tự động nhận diện khuôn mặt & chống giả mạo (Liveness)');

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        children: [
          SizedBox(
            width: outerW,
            height: outerH,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: outerW,
                  height: outerH,
                  child: CustomPaint(
                    painter: _OvalProgressPainter(
                      progress: _hasCheckedIn ? 1.0 : _progress,
                      trackColor: SaColors.border,
                      progressColor: ringColor,
                    ),
                  ),
                ),
                ClipOval(
                  child: SizedBox(
                    width: innerW,
                    height: innerH,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(child: _buildCameraPreviewInsideOval()),
                        CustomPaint(
                          size: const Size(innerW, innerH),
                          painter: _FaceGuidePainter(
                            color: _hasCheckedIn
                                ? const Color(0xFF4ADE80)
                                : Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        if (_isScanning)
                          AnimatedBuilder(
                            animation: _scanController,
                            builder: (context, child) {
                              final topPos = 32 + (_scanController.value * 304);
                              return Positioned(
                                top: topPos,
                                left: 20,
                                right: 20,
                                child: Container(
                                  height: 3,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Color(0xFF38BDF8),
                                        Colors.white,
                                        Color(0xFF38BDF8),
                                        Colors.transparent,
                                      ],
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0xAA38BDF8),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        Positioned(
                          bottom: 20,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.58),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _hasCheckedIn
                                  ? 'ĐÃ XÁC THỰC'
                                  : _isScanning
                                  ? 'ĐANG QUÉT ${(_progress * 100).toInt()}%'
                                  : _isCameraReady
                                  ? 'CAMERA TRỰC TIẾP'
                                  : 'CAMERA TRƯỚC SẴN SÀNG',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: _hasCheckedIn
                                    ? const Color(0xFF4ADE80)
                                    : Colors.white,
                              ),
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
          const SizedBox(height: 12),
          Text(
            statusTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _hasCheckedIn
                  ? SaColors.successText
                  : SaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            statusSub,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: SaColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: SaColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ScanTipItem(
                  icon: Icons.wb_sunny_outlined,
                  label: 'Đủ ánh sáng',
                ),
                _ScanTipItem(icon: Icons.face_outlined, label: 'Không che mặt'),
                _ScanTipItem(
                  icon: Icons.center_focus_strong_outlined,
                  label: 'Nhìn thẳng',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isScanning || _hasCheckedIn || store.loading
                  ? null
                  : _startFaceVerification,
              child: Text(
                _isScanning
                    ? 'Đang soát khuôn mặt...'
                    : _hasCheckedIn
                    ? 'Đã điểm danh'
                    : store.active == null
                    ? 'Tải lại phiên điểm danh'
                    : 'Bắt đầu quét khuôn mặt',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    const currentTab = 2;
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

class _OvalProgressPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  _OvalProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawOval(rect.deflate(3), trackPaint);

    if (progress > 0) {
      const startAngle = -3.1415926535 / 2;
      final sweepAngle = 2 * 3.1415926535 * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        rect.deflate(3),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OvalProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor;
  }
}

class _FaceGuidePainter extends CustomPainter {
  final Color color;

  _FaceGuidePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    canvas.drawLine(
      Offset(centerX, 34),
      Offset(centerX, size.height - 52),
      paint,
    );
    canvas.drawLine(
      Offset(34, centerY - 6),
      Offset(size.width - 34, centerY - 6),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FaceGuidePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _ScanTipItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ScanTipItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: SaColors.primary),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: SaColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
