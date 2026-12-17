import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_student/core/attendance/attendance_signals.dart';
import 'package:frontend_student/core/ble/ble_models.dart';
import 'package:frontend_student/core/ble/ble_scanner.dart';
import 'package:frontend_student/core/location/gps_evidence.dart';
import 'package:frontend_student/features/lecturer/lecturer_attendance_screen.dart';

class _Radio implements BleScanner {
  final done = Completer<List<BleEvidence>>();
  void Function(BleEvidence)? reading;
  int cancels = 0;
  @override
  Future<List<BleEvidence>> scan({
    required Duration duration,
    BleExpectation? expected,
    void Function(BleEvidence)? onReading,
  }) {
    reading = onReading;
    return done.future;
  }

  @override
  Future<void> cancel() async {
    cancels++;
  }

  @override
  Future<void> dispose() => cancel();
}

void main() {
  const room = BleExpectation(
    beaconId: 'B',
    roomId: 'R',
    deviceName: 'C6',
    serviceUuid: 'uuid',
  );
  final beacon = mapC6Advertisement(
    manufacturerData: {0xffff: List.filled(24, 1)},
    advName: 'C6',
    rssi: -52,
    scannedAt: DateTime.now(),
    scanDuration: attendanceBleScanDuration,
  )!;
  final point = GpsEvidence(
    latitude: 21,
    longitude: 105,
    accuracyMeters: 5,
    capturedAt: DateTime.now(),
  );

  test(
    'starts face immediately, freezes one result and ignores late callbacks',
    () async {
      final radio = _Radio();
      final face = Completer<String>();
      final gps = Completer<GpsEvidence>();
      var opened = false;
      final result = AttendanceSignals.during<String>(
        verify: () {
          opened = true;
          return face.future;
        },
        expected: room,
        scanner: radio,
        locate: () => gps.future,
      );
      expect(opened, isTrue);
      expect(radio.reading, isNotNull);
      face.complete('verified');
      final snapshot = await result.timeout(const Duration(seconds: 1));
      expect(snapshot.proof, 'verified');
      expect(radio.cancels, 1);
      gps.complete(point);
      radio.reading!(beacon);
      radio.done.complete([beacon]);
      await Future<void>.delayed(Duration.zero);
      expect(snapshot.signals.toJson(), {
        'bleMissing': 'pending',
        'gpsMissing': 'pending',
      });
    },
  );
  test(
    'captures an early C6 broadcast even before BLE discovery finishes',
    () async {
      final radio = _Radio();
      final face = Completer<String>();
      final result = AttendanceSignals.during<String>(
        verify: () => face.future,
        expected: room,
        scanner: radio,
        locate: () async => point,
      );
      radio.reading!(beacon);
      await Future<void>.delayed(Duration.zero);
      face.complete('verified');
      final snapshot = (await result).signals.toJson();
      expect(snapshot['bleEvidence']['c6Token'], beacon.c6Token);
      expect(snapshot['gpsEvidence']['latitude'], 21);
      expect(radio.done.isCompleted, isFalse);
    },
  );
  test('denied permissions do not block face success', () async {
    final radio = _Radio();
    final face = Completer<String>();
    final result = AttendanceSignals.during<String>(
      verify: () => face.future,
      expected: room,
      scanner: radio,
      locate: () async => throw Exception('denied'),
    );
    radio.done.completeError(Exception('off'));
    await Future<void>.delayed(Duration.zero);
    face.complete('verified');
    final snapshot = await result;
    expect(snapshot.proof, 'verified');
    expect(snapshot.signals.toJson(), {
      'bleMissing': 'unavailable',
      'gpsMissing': 'unavailable',
    });
  });
  test('lecturer sees one frozen status for each source', () {
    expect(
      attendanceSignalLabel({'ble': 'verified', 'gps': 'pending'}),
      'BLE đúng phòng\nGPS chưa có kết quả',
    );
    expect(attendanceSignalLabel(null), '');
  });
}
