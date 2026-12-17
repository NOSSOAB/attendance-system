import type { AttendanceEvidence } from './attendance.domain';
import { BleTestConfig } from './ble-test.config';

type SignalSession = Parameters<typeof BleTestConfig.fromSession>[0] &
  Parameters<typeof BleTestConfig.validate>[2];

// This snapshot describes the device at submission time. No signal decides attendance.
export function assessSignals(
  body: AttendanceEvidence,
  session: SignalSession,
  now: Date,
) {
  const ble = body.bleEvidence;
  const { failure, beacon } = BleTestConfig.inspect(
    ble,
    BleTestConfig.fromSession(session),
    session,
  );
  const bleEvidence = ble
    ? {
        beaconId: beacon?.beaconId ?? null,
        roomId: beacon?.roomId ?? null,
        deviceName: ble.deviceName ?? null,
        serviceUuid: ble.serviceUuid ?? null,
        rssi: ble.rssi ?? null,
        scannedAt: ble.scannedAt ?? null,
        scanDurationMs: ble.scanDurationMs ?? null,
      }
    : null;
  const gps = body.gpsEvidence;
  const captured = Date.parse(gps?.capturedAt ?? '');
  const fresh =
    Number.isFinite(captured) && Math.abs(now.getTime() - captured) <= 120_000;
  const bleStatus = !ble
    ? (body.bleMissing ?? 'unavailable')
    : failure === 'BLE_ROOM_MISMATCH'
      ? 'wrong_room'
      : failure
        ? 'invalid'
        : 'verified';
  const gpsStatus = !gps
    ? (body.gpsMissing ?? 'unavailable')
    : !fresh
      ? 'stale'
      : (gps.accuracyMeters ?? Infinity) > 100
        ? 'imprecise'
        : 'available';
  return {
    bleEvidence,
    gpsEvidence: gps ? { ...gps } : null,
    faceEvidence: body.faceEvidence ? { ...body.faceEvidence } : null,
    signals: { ble: bleStatus, gps: gpsStatus },
  };
}
