import type {
  AttendanceFailureReason,
  BleEvidence,
  BleSessionExpectation,
} from './attendance.domain';
import { parseRegistry, verifyBleC6Token } from './ble-c6-verifier';

export const BLE_SCAN_MIN_MS = 5_000;
export const BLE_SCAN_MAX_MS = 8_000;
export const BLE_SCAN_DEFAULT_MS = 6_500;

export class BleTestConfig {
  static readonly beaconId =
    process.env.BLE_TEST_BEACON_ID?.trim() || 'ESP32_TEST_01';
  static readonly deviceName =
    process.env.BLE_TEST_DEVICE_NAME?.trim() || 'ATTENDANCE_BLE_TEST';
  static readonly serviceUuid =
    process.env.BLE_TEST_SERVICE_UUID?.trim().toLowerCase() ||
    '12345678-1234-1234-1234-123456789abc';

  static forRoom(room: string): BleSessionExpectation {
    const roomId = BleTestConfig.demoRoomId() || BleTestConfig.toRoomId(room);
    const devices = BleTestConfig.devicesForRoom(roomId);
    return {
      beaconId: devices[0]?.beaconId ?? BleTestConfig.beaconId,
      roomId,
      deviceName: BleTestConfig.deviceName,
      serviceUuid: BleTestConfig.serviceUuid,
      deviceIds: devices.map((device) => device.deviceId),
    };
  }

  static fromSession(session: {
    beaconId?: string | null;
    roomId?: string | null;
    bleServiceUuid?: string | null;
    schedule: { room: string };
  }): BleSessionExpectation {
    const fallback = BleTestConfig.forRoom(session.schedule.room);
    const demoRoomId = BleTestConfig.demoRoomId();
    const beaconId = demoRoomId
      ? fallback.beaconId
      : session.beaconId?.trim() || fallback.beaconId;
    const roomId = demoRoomId || session.roomId?.trim() || fallback.roomId;
    return {
      ...fallback,
      beaconId,
      roomId,
      serviceUuid:
        session.bleServiceUuid?.trim().toLowerCase() || fallback.serviceUuid,
      deviceIds: BleTestConfig.devicesForRoom(roomId).map(
        (device) => device.deviceId,
      ),
    };
  }

  static validate(
    evidence: BleEvidence | null | undefined,
    expected: BleSessionExpectation,
    session: {
      openedAt?: Date | string | null;
      closesAt?: Date | string | null;
    },
  ): AttendanceFailureReason | null {
    return BleTestConfig.inspect(evidence, expected, session).failure;
  }

  static inspect(
    evidence: BleEvidence | null | undefined,
    expected: BleSessionExpectation,
    session: {
      openedAt?: Date | string | null;
      closesAt?: Date | string | null;
    },
  ): {
    failure: AttendanceFailureReason | null;
    beacon: ReturnType<typeof verifyBleC6Token>;
  } {
    if (!evidence) {
      return { failure: 'BLE_NOT_FOUND', beacon: null };
    }
    if (evidence.isMock) return { failure: 'INVALID_EVIDENCE', beacon: null };

    const scannedAt = evidence.scannedAt ? new Date(evidence.scannedAt) : null;
    const scanDurationMs = Number(evidence.scanDurationMs);
    const openedAt = session.openedAt ? new Date(session.openedAt) : null;
    const closesAt = session.closesAt ? new Date(session.closesAt) : null;

    if (
      !scannedAt ||
      Number.isNaN(scannedAt.getTime()) ||
      !Number.isFinite(scanDurationMs) ||
      // A signed broadcast can arrive before the face check finishes.
      scanDurationMs < (evidence.c6Token ? 1 : BLE_SCAN_MIN_MS) ||
      scanDurationMs > BLE_SCAN_MAX_MS ||
      Math.abs(Date.now() - scannedAt.getTime()) > 2 * 60_000 ||
      (openedAt && scannedAt.getTime() < openedAt.getTime()) ||
      (closesAt && scannedAt.getTime() > closesAt.getTime()) ||
      scannedAt.getTime() > Date.now() + 30_000
    ) {
      return { failure: 'INVALID_EVIDENCE', beacon: null };
    }

    const authenticated = evidence.c6Token
      ? verifyBleC6Token(evidence.c6Token)
      : null;
    if (!authenticated) return { failure: 'INVALID_EVIDENCE', beacon: null };
    if (authenticated.roomId !== expected.roomId) {
      return { failure: 'BLE_ROOM_MISMATCH', beacon: authenticated };
    }

    return { failure: null, beacon: authenticated };
  }

  static toRoomId(room: string) {
    const normalized = room
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .toUpperCase()
      .replace(/[^A-Z0-9]+/g, '_')
      .replace(/^_+|_+$/g, '');
    return `ROOM_${normalized || 'TEST'}`;
  }

  private static demoRoomId() {
    return process.env.BLE_DEMO_ROOM_ID?.trim() || '';
  }

  private static devicesForRoom(roomId: string) {
    return [
      ...parseRegistry(process.env.BLE_C6_DEVICES_JSON ?? '').values(),
    ].filter((device) => device.roomId === roomId);
  }
}
