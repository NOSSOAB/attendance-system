import '../../core/api/student_home_api_service.dart';
import '../../core/api/face_auth_api_service.dart';
import '../../core/ble/ble_scanner.dart';
import '../../core/attendance/attendance_signals.dart';
import '../../shared/models/student_home_model.dart';
import '../face_verification/mobile_face_verification_screen.dart';
import 'student_controller.dart';

/// The UI owns navigation/camera lifetime. Only scanAttendance can accept a scan.
class AttendanceFlow {
  AttendanceFlow(this.student);
  final StudentController student;
  final _scanner = BleScannerFactory.create();
  bool _cancelled = false;
  bool _running = false;
  Future<void> dispose() async {
    _cancelled = true;
    await _scanner.dispose();
  }

  Future<AttendanceSubmissionResult?> submit(
    StudentScheduleItemModel item,
    Future<Object?> Function() verify,
    void Function(int) step,
  ) async {
    if (_running || _cancelled) return null;
    _running = true;
    try {
      if (!item.canAttend || item.sessionId == null) {
        throw Exception('Phiên chưa mở hoặc đã đóng');
      }
      step(0);
      final attempt = await AttendanceSignals.during(
        verify: verify,
        scanner: _scanner,
        expected: item.expectedBle,
      );
      final proof = attempt.proof;
      if (proof == null || _cancelled) return null;
      final mobile = proof is MobileFaceVerificationResult ? proof : null;
      final legacy = proof is FaceVerificationResult ? proof : null;
      if (mobile == null && legacy == null) {
        throw Exception('Thiếu kết quả xác thực');
      }
      final verifiedAt = DateTime.now().toUtc();
      step(1);
      return await StudentHomeApiService(
        accessToken: student.session.accessToken,
      ).scanAttendance(
        schoolCode: student.school.code,
        mssv: student.session.user.code,
        sessionId: item.sessionId!,
        mobileFaceSessionId: mobile?.mobileFaceSessionId,
        faceSessionId: legacy?.faceSessionId,
        faceSessionToken: legacy?.faceSessionToken,
        faceShard: legacy?.faceShard,
        signals: attempt.signals,
        faceScore:
            mobile?.similarity ??
            (legacy?.similarityPercent == null
                ? null
                : legacy!.similarityPercent! / 100),
        faceVerifiedAt: verifiedAt,
      );
    } finally {
      _running = false;
    }
  }
}
