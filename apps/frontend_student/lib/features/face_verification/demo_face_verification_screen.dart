import 'package:flutter/material.dart';

import 'mobile_face_scan_overlay.dart';
import 'mobile_face_verification_view.dart';

/// Visual-only walkthrough. No camera, biometric data, GPS, BLE or server call.
class DemoFaceVerificationScreen extends StatefulWidget {
  final String courseCode;

  const DemoFaceVerificationScreen({super.key, required this.courseCode});

  @override
  State<DemoFaceVerificationScreen> createState() =>
      _DemoFaceVerificationScreenState();
}

class _DemoFaceVerificationScreenState
    extends State<DemoFaceVerificationScreen> {
  int _stage = 0;
  static const _phases = [
    FaceGuidePhase.align,
    FaceGuidePhase.turnLeft,
    FaceGuidePhase.turnRight,
    FaceGuidePhase.forward,
    FaceGuidePhase.success,
  ];
  static const _instructions = [
    'Đưa khuôn mặt vào khung',
    'Quay nhẹ sang trái',
    'Quay nhẹ sang phải',
    'Nhìn thẳng vào camera',
    'Mô phỏng hoàn tất',
  ];
  static const _details = [
    'Bản demo giao diện, không dùng camera thật',
    'Di chuyển đầu theo khuôn mặt hướng dẫn',
    'Di chuyển đầu theo khuôn mặt hướng dẫn',
    'Giữ khuôn mặt ổn định trong giây lát',
    'Không ghi nhận điểm danh thật',
  ];

  void _next() {
    if (_stage == _phases.length - 1) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _stage++);
    }
  }

  @override
  Widget build(BuildContext context) => MobileFaceVerificationView(
    courseCode: widget.courseCode,
    instruction: _instructions[_stage],
    detail: _details[_stage],
    cameraPreview: const ColoredBox(color: Color(0xFF2D4964)),
    faceAligned: _stage > 0,
    guidePhase: _phases[_stage],
    showRetry: false,
    demoActionLabel: _stage == _phases.length - 1
        ? 'Về trang chủ'
        : 'Giả lập thao tác',
    onDemoAction: _next,
    onClose: () => Navigator.of(context).pop(false),
    onRetry: _next,
  );
}
