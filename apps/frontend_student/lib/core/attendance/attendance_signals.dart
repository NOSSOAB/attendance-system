import 'dart:async';
import '../ble/ble_models.dart';
import '../ble/ble_scanner.dart';
import '../location/gps_evidence.dart';
import '../location/gps_evidence_collector.dart';

/// Exactly one immutable snapshot per face attempt. No waiting or late upload.
class AttendanceSignals {
  final BleEvidence? ble;
  final GpsEvidence? gps;
  final String? bleMissing;
  final String? gpsMissing;
  final int scanMs;

  const AttendanceSignals._(
    this.ble,
    this.gps,
    this.bleMissing,
    this.gpsMissing,
    this.scanMs,
  );

  Map<String, dynamic> toJson() => {
    if (ble != null)
      'bleEvidence': {
        'c6Token': ble!.c6Token,
        'rssi': ble!.rssi,
        'isMock': ble!.isMock,
        'scannedAt': ble!.scannedAt.toUtc().toIso8601String(),
        'scanDurationMs': scanMs,
      }
    else
      'bleMissing': bleMissing,
    if (gps != null) 'gpsEvidence': gps!.toJson() else 'gpsMissing': gpsMissing,
  };

  static Future<({T? proof, AttendanceSignals signals})> during<T>({
    required Future<T?> Function() verify,
    required BleScanner scanner,
    required BleExpectation expected,
    Future<GpsEvidence> Function()? locate,
    bool enabled = const bool.fromEnvironment(
      'BLE_ATTENDANCE_ENABLED',
      defaultValue: true,
    ),
  }) async {
    final timer = Stopwatch()..start();
    BleEvidence? ble;
    GpsEvidence? gps;
    var bleState = enabled ? 'pending' : 'unavailable';
    var gpsState = 'pending';
    bool matches(BleEvidence b) =>
        expected.deviceIds.isEmpty || expected.deviceIds.contains(b.c6DeviceId);
    void observe(BleEvidence b) {
      if (!timer.isRunning || b.c6DeviceId == null) return;
      final previous = ble;
      if (previous == null ||
          (matches(b) && !matches(previous)) ||
          (matches(b) == matches(previous) && b.rssi > previous.rssi)) {
        ble = b;
      }
    }

    Future<void> scan() async {
      try {
        final results = await scanner.scan(
          duration: attendanceBleScanDuration,
          expected: expected,
          onReading: observe,
        );
        if (!timer.isRunning) return;
        for (final b in results) {
          observe(b);
        }
        bleState = 'not_found';
      } catch (_) {
        bleState = 'unavailable';
      }
    }

    Future<void> position() async {
      try {
        final point =
            await (locate ??
                const GpsEvidenceCollector().captureCurrentPosition)();
        if (!timer.isRunning) return;
        if (point.latitude.abs() <= 90 &&
            point.longitude.abs() <= 180 &&
            point.accuracyMeters.isFinite &&
            point.accuracyMeters >= 0) {
          gps = point;
        } else {
          gpsState = 'unavailable';
        }
      } catch (_) {
        gpsState = 'unavailable';
      }
    }

    try {
      final verification = verify();
      if (enabled) unawaited(scan());
      unawaited(position());
      final proof = await verification;
      timer.stop();
      return (
        proof: proof,
        signals: AttendanceSignals._(
          ble,
          gps,
          ble == null ? bleState : null,
          gps == null ? gpsState : null,
          timer.elapsedMilliseconds.clamp(
            1,
            attendanceBleScanDuration.inMilliseconds,
          ),
        ),
      );
    } finally {
      timer.stop();
      if (enabled) unawaited(scanner.cancel().catchError((Object _) {}));
    }
  }
}
