import { Test, TestingModule } from '@nestjs/testing';
import { createCipheriv } from 'crypto';
import { PrismaTenantService } from '../../database/prisma/prisma-tenant.service';
import { FaceAuthService } from './face-auth.service';
import { MobileFaceAuthService } from './mobile-face-auth.service';
import { StudentsService } from './students.service';

describe('StudentsService', () => {
  let service: StudentsService;
  let prismaTenant: { getClient: jest.Mock };
  let faceAuth: {
    startSession: jest.Mock;
    getSession: jest.Mock;
    deleteSession: jest.Mock;
  };
  let mobileFaceAuth: {
    start: jest.Mock;
    complete: jest.Mock;
    getVerified: jest.Mock;
    enrollTrusted: jest.Mock;
  };

  beforeEach(async () => {
    prismaTenant = {
      getClient: jest.fn(),
    };
    faceAuth = {
      startSession: jest.fn(),
      getSession: jest.fn(),
      deleteSession: jest.fn(),
    };
    mobileFaceAuth = {
      start: jest.fn(),
      complete: jest.fn(),
      getVerified: jest.fn(),
      enrollTrusted: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        StudentsService,
        {
          provide: PrismaTenantService,
          useValue: prismaTenant,
        },
        {
          provide: FaceAuthService,
          useValue: faceAuth,
        },
        {
          provide: MobileFaceAuthService,
          useValue: mobileFaceAuth,
        },
      ],
    }).compile();

    service = module.get<StudentsService>(StudentsService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  it('shows an open attendance session before an expired earlier class on home', async () => {
    jest
      .spyOn(service as any, 'getStudentContext')
      .mockResolvedValue({ student: { id: 1 } });
    jest
      .spyOn(service as any, 'getStudentOfferingAccess')
      .mockResolvedValue({ hasOfferingData: false });
    jest.spyOn(service as any, 'buildSchedulePayload').mockResolvedValue({
      scheduleCount: 2,
      items: [
        { courseCode: '020205', sessionId: 17, canAttend: false },
        { courseCode: 'DB202', sessionId: 18, canAttend: true },
      ],
    });
    jest
      .spyOn(service as any, 'buildAttendanceHistoryPayload')
      .mockResolvedValue({ items: [] });
    jest
      .spyOn(service, 'getNotifications')
      .mockResolvedValue({ unreadCount: 0, items: [] } as any);
    jest.spyOn(service as any, 'mapStudentProfile').mockReturnValue({});

    const result = await service.getStudentHome({
      schoolCode: 'HUCE',
      mssv: '1389570',
    });

    expect(result.summary.openAttendanceCount).toBe(1);
    expect(result.todaySchedules.map((item) => item.courseCode)).toEqual([
      'DB202',
      '020205',
    ]);
  });

  it('rejects a new face verification after a successful attendance', async () => {
    const studentPrisma = {
      student: {
        findFirst: jest.fn().mockResolvedValue({
          id: 1,
          mssv: '1389570',
          faceIdentityKey: 'person_A',
        }),
      },
      attendanceSession: {
        findFirst: jest.fn().mockResolvedValue({
          id: 9,
          status: 'open',
          closesAt: new Date(Date.now() + 10 * 60 * 1000),
          records: [{ scanResult: 'success', status: 'present' }],
        }),
      },
    };
    prismaTenant.getClient.mockReturnValue(studentPrisma);
    faceAuth.startSession.mockResolvedValue({
      session_id: 'new-face-session',
      session_token: 'new-face-token',
      shard: 'face-01',
      stage: 'LIVENESS',
    });

    await expect(
      service.startAttendanceFaceSession({
        schoolCode: 'HUCE',
        mssv: '1389570',
        sessionId: 9,
      }),
    ).rejects.toThrow('Sinh viên đã điểm danh trong phiên này');
    expect(faceAuth.startSession).not.toHaveBeenCalled();
  });

  it('rejects face verification before the attendance window opens', async () => {
    const studentPrisma = {
      student: {
        findFirst: jest.fn().mockResolvedValue({
          id: 1,
          mssv: '1389570',
          faceIdentityKey: 'person_A',
        }),
      },
      attendanceSession: {
        findFirst: jest.fn().mockResolvedValue({
          id: 9,
          status: 'open',
          openedAt: new Date(Date.now() + 10 * 60 * 1000),
          closesAt: new Date(Date.now() + 30 * 60 * 1000),
          records: [],
        }),
      },
    };
    prismaTenant.getClient.mockReturnValue(studentPrisma);

    await expect(
      service.startAttendanceFaceSession({
        schoolCode: 'HUCE',
        mssv: '1389570',
        sessionId: 9,
      }),
    ).rejects.toThrow('Buổi học này chưa mở điểm danh');
    expect(faceAuth.startSession).not.toHaveBeenCalled();
  });

  it('disables the attendance action after check-in', () => {
    const state = (service as any).deriveAttendanceState(
      { status: 'open' },
      { status: 'present', scanResult: 'success' },
    );

    expect(state.code).toBe('checked_in');
    expect(state.canAttend).toBe(false);
  });

  it('treats an expired open session as closed in the student UI state', () => {
    const state = (service as any).deriveAttendanceState(
      {
        status: 'open',
        openedAt: new Date(Date.now() - 60_000),
        closesAt: new Date(Date.now() - 1_000),
      },
      null,
    );

    expect(state.code).toBe('closed');
    expect(state.canAttend).toBe(false);
  });

  it('scopes mobile identity by school before completing verification', async () => {
    prismaTenant.getClient.mockReturnValue({
      student: {
        findFirst: jest.fn().mockResolvedValue({
          id: 1,
          mssv: '1389570',
          faceIdentityKey: 'person_A',
          school: { code: 'HUCE' },
          studentClass: { faculty: {} },
        }),
      },
    });
    mobileFaceAuth.complete.mockResolvedValue({ verified: true });

    await service.completeMobileAttendanceFaceSession({
      schoolCode: 'HUCE',
      mssv: '1389570',
      sessionId: 'mobile-session-123456',
      nonce: 'nonce-value-with-enough-length',
      embedding: [1, ...Array<number>(127).fill(0)],
      publicKey: 'public-key-value-with-enough-length',
      signature: 'signature-value',
      livenessProof: {
        actions: ['blink', 'smile', 'turn'],
        completedAt: new Date().toISOString(),
        frameCount: 60,
        blinkPeak: 0.9,
        smilePeak: 0.9,
        turnPeak: 25,
        neutralBlinkMax: 0.1,
        neutralSmileMax: 0.1,
        neutralTurnMax: 2,
      },
    });

    expect(mobileFaceAuth.complete).toHaveBeenCalledWith(
      expect.objectContaining({ expectedIdentityKey: 'HUCE:person_A' }),
    );
  });

  it('uses active course-offering registrations instead of the legacy class schedule', async () => {
    const context = {
      student: { id: 11, classId: 7 },
      prisma: {
        courseOfferingEnrollment: {
          findMany: jest.fn().mockResolvedValue([
            {
              offeringId: 41,
              isActive: true,
              offering: { isActive: true },
            },
            {
              offeringId: 42,
              isActive: false,
              offering: { isActive: true },
            },
          ]),
        },
      },
    };

    const access = await (service as any).getStudentOfferingAccess(context);

    expect(access).toEqual({
      hasOfferingData: true,
      activeOfferingIds: [41],
      allOfferingIds: [41, 42],
    });
    expect(
      (service as any).buildStudentScheduleWhere(context, access, true),
    ).toEqual({ isActive: true, offeringId: { in: [41] } });
    expect(
      (service as any).buildStudentScheduleWhere(context, access, false),
    ).toEqual({ offeringId: { in: [41, 42] } });
  });

  it('keeps the class-based schedule fallback when offering data is unavailable', async () => {
    const context = {
      student: { id: 11, classId: 7 },
      prisma: {},
    };

    const access = await (service as any).getStudentOfferingAccess(context);

    expect(access.hasOfferingData).toBe(false);
    expect(
      (service as any).buildStudentScheduleWhere(context, access, true),
    ).toEqual({ isActive: true, classId: 7, offeringId: null });
  });
  it.each(['present', 'late'])('recovers a lost %s reply after close without writing twice', async (status) => {
    const record = { status, scanResult: 'success', faceSessionId: 'mobile:proof' };
    const prisma = {
      attendanceSession: {
        findFirst: jest.fn().mockResolvedValue({ status: 'closed', records: [record] }),
      },
      $transaction: jest.fn(),
    };
    jest.spyOn(service as any, 'getStudentContext').mockResolvedValue({ prisma, student: { id: 1 } });
    jest.spyOn(service as any, 'getStudentOfferingAccess').mockResolvedValue({ hasOfferingData: false });
    await expect(service.scanAttendance({ sessionId: 1, mobileFaceSessionId: 'proof' }))
      .resolves.toMatchObject({ status, scanState: 'success', canRetry: false });
    await expect(service.scanAttendance({ sessionId: 1, mobileFaceSessionId: 'other' }))
      .resolves.toMatchObject({ status: 'rejected_session_closed' });
    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('rejects a submission if the lecturer closes before the write lock is acquired', async () => {
    const tx = {
      $queryRaw: jest.fn(),
      attendanceSession: { findUnique: jest.fn().mockResolvedValue({ status: 'closed' }) },
      attendanceRecord: { create: jest.fn() },
    };
    const context = { student: { id: 1 }, prisma: { $transaction: (fn) => fn(tx) } };
    await expect((service as any).saveAttendanceAttempt(context, 9, {}))
      .resolves.toMatchObject({ outcome: 'closed' });
    expect(tx.attendanceRecord.create).not.toHaveBeenCalled();
  });


  describe('one attendance snapshot per face proof', () => {
    const now = new Date();
    const session = {
      id: 9, status: 'open', attendanceDate: now,
      openedAt: new Date(now.getTime() - 60_000),
      lateAt: new Date(now.getTime() + 300_000),
      closesAt: new Date(now.getTime() + 600_000),
      schedule: {
        room: 'A101', course: { code: 'TEST', name: 'Test' },
        lecturer: { fullName: 'Test' }, startTime: '07:00', endTime: '09:00',
      },
      records: [],
    };
    const body = {
      sessionId: 9, schoolCode: 'HUCE', mssv: 'SV1',
      mobileFaceSessionId: 'mobile-session-123456',
      faceEvidence: { verified: true, verifiedAt: now.toISOString() },
    };
    const create = jest.fn(({ data }) => Promise.resolve({ id: 1, ...data }));
    beforeEach(() => {
      create.mockClear();
      const db = {
        $queryRaw: jest.fn().mockResolvedValue([{ id: 9 }]),
        $transaction: (fn: (tx: unknown) => Promise<unknown>): Promise<unknown> => fn(db),
        student: { findFirst: jest.fn().mockResolvedValue({
          id: 1, classId: 1, mssv: 'SV1', faceIdentityKey: 'SV1', school: { code: 'HUCE' },
        }) },
        attendanceSession: {
          findFirst: jest.fn().mockResolvedValue(session),
          findUnique: jest.fn().mockResolvedValue(session),
        },
        attendanceRecord: { findUnique: jest.fn().mockResolvedValue(null), create },
        studentNotification: { create: jest.fn().mockResolvedValue({ id: 1 }) },
      };
      prismaTenant.getClient.mockReturnValue(db);
    });

    it('accepts the verified face before either radio has returned', async () => {
      const result = await service.scanAttendance({
        ...body, bleMissing: 'pending', gpsMissing: 'unavailable',
      });
      expect(result).toMatchObject({ scanState: 'success' });
      expect(mobileFaceAuth.getVerified).toHaveBeenCalledTimes(1);
      expect(create).toHaveBeenCalledTimes(1);
      expect(create.mock.calls[0][0].data).toMatchObject({
        status: 'present', decisionReason: null,
        evidence: { signals: { ble: 'pending', gps: 'unavailable' } },
      });
    });

    it('keeps an invalid beacon and low accuracy GPS as information only', async () => {
      const result = await service.scanAttendance({
        ...body,
        bleEvidence: { isMock: true, c6Token: 'invalid' },
        gpsEvidence: { accuracyMeters: 180, capturedAt: now.toISOString() },
      });
      expect(result).toMatchObject({ scanState: 'success' });
      const evidence = create.mock.calls[0][0].data.evidence;
      expect(evidence.signals).toEqual({ ble: 'invalid', gps: 'imprecise' });
      expect(evidence.bleEvidence).not.toHaveProperty('c6Token');
    });

    it('does not trust a client claiming the face was verified', async () => {
      mobileFaceAuth.getVerified.mockRejectedValue(new Error('unverified'));
      await expect(service.scanAttendance(body)).rejects.toThrow('unverified');
      expect(create).not.toHaveBeenCalled();
    });
  });

  it('processes 300 concurrent face, BLE and GPS attendance results', async () => {
    const now = new Date();
    const previousRegistry = process.env.BLE_C6_DEVICES_JSON;
    const key = Buffer.from('0123456789abcdeffedcba9876543210', 'hex');
    process.env.BLE_C6_DEVICES_JSON = JSON.stringify([{
      deviceId: 'a1b2c3d4',
      beaconId: 'ESP32_TEST_01',
      roomId: 'ROOM_A101',
      keyHex: key.toString('hex'),
    }]);
    const nonce = Buffer.from('d4c3b2a10100000001020304', 'hex');
    const cipher = createCipheriv('aes-128-gcm', key, nonce, {
      authTagLength: 8,
    });
    const encrypted = Buffer.concat([
      cipher.update(Buffer.from('d4c3b2a1', 'hex')),
      cipher.final(),
    ]);
    const c6Token = Buffer.concat([
      Buffer.from('ffff', 'hex'),
      nonce,
      encrypted,
      cipher.getAuthTag(),
    ]).toString('base64');
    const studentPrisma = {
      $queryRaw: jest.fn().mockResolvedValue([{ id: 9 }]),
      $transaction: (run: (tx: unknown) => Promise<unknown>): Promise<unknown> =>
        run(studentPrisma),
      student: {
        findFirst: jest.fn().mockImplementation(({ where }) =>
          Promise.resolve({
            id: Number(String(where.mssv).replace(/\D/g, '')),
            mssv: where.mssv,
            classId: 7,
            faceIdentityKey: `person_${where.mssv}`,
          }),
        ),
      },
      attendanceSession: {
        findUnique: jest.fn().mockResolvedValue({
          status: 'open',
          openedAt: new Date(now.getTime() - 60_000),
          closesAt: new Date(now.getTime() + 10 * 60_000),
        }),
        findFirst: jest.fn().mockResolvedValue({
          id: 9,
          status: 'open',
          attendanceDate: now,
          openedAt: new Date(now.getTime() - 60_000),
          lateAt: new Date(now.getTime() + 5 * 60_000),
          closesAt: new Date(now.getTime() + 10 * 60_000),
          beaconId: 'ESP32_TEST_01',
          roomId: 'ROOM_A101',
          bleServiceUuid: '12345678-1234-1234-1234-123456789abc',
          bleMinRssi: -80,
          records: [],
          schedule: {
            room: 'A101',
            startTime: '07:00',
            endTime: '09:00',
            course: { code: 'LOAD300', name: 'Load test 300' },
            lecturer: { fullName: 'Load Test' },
          },
        }),
      },
      attendanceRecord: {
        findUnique: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation(({ data }) =>
          Promise.resolve({
            id: data.studentId,
            ...data,
          }),
        ),
      },
      studentNotification: {
        create: jest.fn().mockResolvedValue({ id: 1 }),
      },
    };
    prismaTenant.getClient.mockReturnValue(studentPrisma);
    faceAuth.getSession.mockImplementation(
      (_shard: string, sessionId: string) => {
        const mssv = sessionId.replace('face-session-', '');
        return Promise.resolve({
          stage: 'SUCCESS',
          final: { ok: true },
          recognition: {
            is_recognized: true,
            best_match_name: `person_${mssv}`,
            similarity: 0.95,
          },
        });
      },
    );
    faceAuth.deleteSession.mockResolvedValue(undefined);
    const scannedAt = now.toISOString();

    const results = await Promise.all(
      Array.from({ length: 300 }, (_, index) => {
        const mssv = `SV${index + 1}`;
        return service.scanAttendance({
          schoolCode: 'HUCE',
          mssv,
          sessionId: 9,
          faceSessionId: `face-session-${mssv}`,
          faceSessionToken: `token-${mssv}`,
          faceShard: `face-${String((index % 40) + 1).padStart(2, '0')}`,
          bleEvidence: {
            c6Token,
            isMock: false,
            rssi: -60,
            scannedAt,
            scanDurationMs: 6_500,
          },
          faceEvidence: {
            verified: true,
            score: 0.95,
            verifiedAt: scannedAt,
          },
          gpsEvidence: {
            latitude: 21.0285,
            longitude: 105.8542,
            accuracyMeters: 8,
            capturedAt: scannedAt,
          },
        });
      }),
    );

    expect(results).toHaveLength(300);
    expect(results.every((result) => 'scanState' in result && result.scanState === 'success')).toBe(
      true,
    );
    expect(studentPrisma.attendanceRecord.create).toHaveBeenCalledTimes(300);
    expect(studentPrisma.studentNotification.create).toHaveBeenCalledTimes(300);
    expect(faceAuth.getSession).toHaveBeenCalledTimes(300);
    expect(faceAuth.deleteSession).toHaveBeenCalledTimes(300);
    if (previousRegistry === undefined) delete process.env.BLE_C6_DEVICES_JSON;
    else process.env.BLE_C6_DEVICES_JSON = previousRegistry;
  });
});
