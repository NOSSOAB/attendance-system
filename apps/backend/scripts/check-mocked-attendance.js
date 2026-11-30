// Run against the seeded *_e2e PostgreSQL databases after npm run build.
// The API listens on a random loopback port and uses a fresh test beacon key.
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const { Client } = require('pg');

const schools = ['HUCE', 'HUST'];
const dbKeys = [
  'DATABASE_URL',
  ...schools.flatMap((school) => [
    `${school}_STUDENT_DATABASE_URL`,
    `${school}_LECTURER_DATABASE_URL`,
  ]),
];
const seenDatabases = new Set();
for (const key of dbKeys) {
  const url = URL.parse(process.env[key] ?? '');
  assert.ok(url && ['postgres:', 'postgresql:'].includes(url.protocol), `Test URL required: ${key}`);
  assert.ok(['127.0.0.1', 'localhost'].includes(url.hostname), `Loopback URL required: ${key}`);
  assert.ok(url.pathname.endsWith('_e2e'), `Test database name must end in _e2e: ${key}`);
  const database = `${url.port || '5432'}${url.pathname}`;
  assert.ok(!seenDatabases.has(database), `Separate test database required: ${key}`);
  seenDatabases.add(database);
}

const stamp = `MOCK${crypto.randomBytes(5).toString('hex').toUpperCase()}`;
const modelId = 'opencv_sface_2021dec_v1';
const beacons = ['ROOM_MOCK_TEST', 'ROOM_MOCK_OTHER'].map((roomId) => ({
  roomId,
  deviceId: crypto.randomBytes(4).toString('hex'),
  beaconId: `${roomId}_C6`,
  keyHex: crypto.randomBytes(16).toString('hex'),
}));
Object.assign(process.env, {
  NODE_ENV: 'production',
  DATABASE_POOL_MAX: '20',
  JWT_SECRET: crypto.randomBytes(32).toString('hex'),
  MOBILE_FACE_AUTH_ENABLED: 'true',
  MOBILE_FACE_MODEL_ID: modelId,
  ATTENDANCE_REQUIRE_BLE: 'true',
  BLE_DEMO_ROOM_ID: '',
  BLE_C6_DEVICES_JSON: JSON.stringify(beacons),
});

const { NestFactory } = require('@nestjs/core');
const { ValidationPipe } = require('@nestjs/common');
const { AppModule } = require('../dist/src/app.module');
const { MobileFaceAuthService } = require('../dist/src/modules/students/mobile-face-auth.service');

const password = crypto.randomBytes(18).toString('hex');
const salt = crypto.randomBytes(16).toString('hex');
const passwordHash = `${salt}:${crypto.scryptSync(password, salt, 64).toString('hex')}`;
const facePath = '/students/attendance/mobile-face-session';
const scanPath = '/students/attendance/scan';
const clients = [];
const cleanup = [];
const sha = (text) => crypto.createHash('sha256').update(text).digest('base64url');
const vector = (index) => Array.from({ length: 128 }, (_, i) => Number(i === index));
let baseUrl;
let passed = 0;
let failed = 0;

async function db(key) {
  const client = new Client({ connectionString: process.env[key] });
  await client.connect();
  clients.push(client);
  return client;
}

async function test(name, run) {
  try {
    const detail = await run();
    console.log(`PASS ${name}${detail ? ` (${detail})` : ''}`);
    passed += 1;
  } catch (error) {
    console.error(`FAIL ${name}: ${error.message}`);
    failed += 1;
  }
}

async function request(path, { body, jwt, status = 200 } = {}) {
  const response = await fetch(`${baseUrl}${path}`, {
    method: body ? 'POST' : 'GET',
    headers: {
      ...(body ? { 'Content-Type': 'application/json' } : {}),
      ...(jwt ? { Authorization: `Bearer ${jwt}` } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
    signal: AbortSignal.timeout(30000),
  });
  const data = await response.json();
  assert.equal(response.status, status, `${path}: ${data.message ?? 'unexpected status'}`);
  return data;
}

async function login(schoolCode, identifier, role = 'student', secret = password, status = 201) {
  const result = await request('/auth/login', {
    body: { schoolCode, identifier, role, password: secret }, status,
  });
  return result.accessToken;
}

async function fixture(central, school, count) {
  const studentDb = await db(`${school}_STUDENT_DATABASE_URL`);
  const lecturerDb = await db(`${school}_LECTURER_DATABASE_URL`);
  const cleanupScope = { school, studentDb, lecturerDb, sessions: [] };
  cleanup.push(cleanupScope);
  const { rows: [course] } = await studentDb.query(
    'SELECT id, "schoolId", "facultyId" FROM "Course" WHERE code=$1 ORDER BY id LIMIT 1',
    ['AI101'],
  );
  assert.ok(course, `Seed course AI101 in ${school} test database first`);
  const { rows: [group] } = await studentDb.query(
    'INSERT INTO "StudentClass" ("facultyId",code,name) VALUES ($1,$2,$2) RETURNING id',
    [course.facultyId, stamp],
  );
  cleanupScope.classId = group.id;

  const lecturerCode = `${stamp}GV`;
  const { rows: [schoolOwner] } = await lecturerDb.query('SELECT id FROM "School" WHERE code=$1', [school]);
  const teacherSql = 'INSERT INTO "Lecturer" ("schoolId","lecturerCode","fullName") VALUES ($1,$2,$2) RETURNING id';
  const schoolTeacher = (await studentDb.query(teacherSql, [course.schoolId, lecturerCode])).rows[0];
  const loginTeacher = (await lecturerDb.query(teacherSql, [schoolOwner.id, lecturerCode])).rows[0];
  cleanupScope.studentTeacherId = schoolTeacher.id;
  cleanupScope.lecturerId = loginTeacher.id;
  await lecturerDb.query('INSERT INTO "LecturerAccount" ("lecturerId","passwordHash") VALUES ($1,$2)',
    [loginTeacher.id, passwordHash]);

  const { rows: [schedule] } = await studentDb.query(`INSERT INTO "Schedule"
    ("courseId","classId","lecturerId","dayOfWeek","startTime","endTime",room)
    VALUES ($1,$2,$3,1,'07:00','23:00',$4) RETURNING id`,
    [course.id, group.id, schoolTeacher.id, stamp]);
  cleanupScope.scheduleId = schedule.id;

  const users = [];
  for (let i = 0; i < count; i += 1) {
    const code = `${stamp}SV${i}`;
    const { rows: [student] } = await studentDb.query(`INSERT INTO "Student"
      ("schoolId","classId",mssv,"fullName","faceIdentityKey") VALUES ($1,$2,$3,$3,$3) RETURNING id`,
      [course.schoolId, group.id, code]);
    await studentDb.query('INSERT INTO "StudentAccount" ("studentId","passwordHash") VALUES ($1,$2)',
      [student.id, passwordHash]);
    const embedding = vector(i);
    await central.query(`INSERT INTO "MobileFaceIdentity"
      ("identityKey","modelId","meanEmbedding","embeddingDimension",threshold,"updatedAt")
      VALUES ($1,$2,$3::jsonb,128,0.62,now())`, [`${school}:${code}`, modelId, JSON.stringify(embedding)]);
    users.push({ id: student.id, code, embedding, keys: crypto.generateKeyPairSync('ec', { namedCurve: 'prime256v1' }) });
  }

  async function openSession() {
    const { rows: [session] } = await studentDb.query(`INSERT INTO "AttendanceSession"
      ("scheduleId","attendanceDate","openedAt","lateAt","closesAt",status,"roomId","beaconId","updatedAt")
      VALUES ($1,now(),now()-interval '1 minute',now()+interval '5 minutes',now()+interval '15 minutes','open',$2,$3,now())
      RETURNING id`, [schedule.id, beacons[0].roomId, beacons[0].beaconId]);
    cleanupScope.sessions.push(session.id);
    return session.id;
  }

  return { school, studentDb, users, lecturerCode, openSession };
}

function ble(beacon = beacons[0]) {
  const nonce = crypto.randomBytes(12);
  nonce.writeUInt32LE(Number.parseInt(beacon.deviceId, 16), 0);
  const cipher = crypto.createCipheriv('aes-128-gcm', Buffer.from(beacon.keyHex, 'hex'), nonce, { authTagLength: 8 });
  const encrypted = Buffer.concat([cipher.update(nonce.subarray(0, 4)), cipher.final()]);
  const token = Buffer.concat([Buffer.from('ffff', 'hex'), nonce, encrypted, cipher.getAuthTag()]).toString('base64');
  return { c6Token: token, isMock: false, rssi: -127, scannedAt: new Date().toISOString(), scanDurationMs: 6500 };
}

function faceBody(user, ticket, embedding) {
  const livenessProof = {
    actions: ticket.livenessActions, completedAt: new Date().toISOString(), frameCount: 14,
    blinkPeak: 0.7, smilePeak: 0.65, turnPeak: 0.4,
    neutralBlinkMax: 0.1, neutralSmileMax: 0.1, neutralTurnMax: 0.08,
  };
  const canonical = [livenessProof.actions.join(','), livenessProof.completedAt, '14',
    ...[0.7, 0.65, 0.4, 0.1, 0.1, 0.08].map((value) => value.toFixed(6))].join('|');
  const payload = [ticket.sessionId, ticket.nonce, ticket.modelId, sha(JSON.stringify(embedding)), sha(canonical)].join('.');
  return {
    protocolVersion: ticket.protocolVersion, sessionId: ticket.sessionId, nonce: ticket.nonce, embedding,
    publicKey: user.keys.publicKey.export({ format: 'der', type: 'spki' }).toString('base64'),
    signature: crypto.sign('sha256', Buffer.from(payload), user.keys.privateKey).toString('base64'),
    livenessProof,
  };
}

async function verifyFace(user, sessionId, embedding = user.embedding) {
  const ticket = await request(facePath, { body: { sessionId }, jwt: user.jwt, status: 201 });
  const body = faceBody(user, ticket, embedding);
  const result = await request(`${facePath}/complete`, { body, jwt: user.jwt, status: 201 });
  return { ticket, body, result };
}

function evidence(sessionId, ticket, override = {}) {
  const now = new Date().toISOString();
  return {
    sessionId, mobileFaceSessionId: ticket.sessionId, bleEvidence: ble(),
    faceEvidence: { verified: true, score: 1, verifiedAt: now },
    gpsEvidence: { latitude: 21.03, longitude: 105.85, accuracyMeters: 8, capturedAt: now },
    ...override,
  };
}

const submit = (user, body, status = 201) => request(scanPath, { jwt: user.jwt, body, status });

async function records(tenant, sessionId, studentId) {
  return (await tenant.studentDb.query(`SELECT "scanResult", status FROM "AttendanceRecord"
    WHERE "sessionId"=$1 AND "studentId"=$2`, [sessionId, studentId])).rows;
}

async function clean(central) {
  for (const item of cleanup.reverse()) {
    const { studentDb, lecturerDb, sessions } = item;
    if (sessions.length) {
      await studentDb.query('DELETE FROM "StudentNotification" WHERE "sessionId"=ANY($1::int[])', [sessions]);
      await studentDb.query('DELETE FROM "AttendanceRecord" WHERE "sessionId"=ANY($1::int[])', [sessions]);
      await studentDb.query('DELETE FROM "AttendanceSession" WHERE id=ANY($1::int[])', [sessions]);
    }
    if (item.scheduleId) await studentDb.query('DELETE FROM "Schedule" WHERE id=$1', [item.scheduleId]);
    if (item.classId) {
      await studentDb.query('DELETE FROM "StudentAccount" WHERE "studentId" IN (SELECT id FROM "Student" WHERE "classId"=$1)', [item.classId]);
      await studentDb.query('DELETE FROM "Student" WHERE "classId"=$1', [item.classId]);
      await studentDb.query('DELETE FROM "StudentClass" WHERE id=$1', [item.classId]);
    }
    if (item.studentTeacherId) await studentDb.query('DELETE FROM "Lecturer" WHERE id=$1', [item.studentTeacherId]);
    if (item.lecturerId) {
      await lecturerDb.query('DELETE FROM "LecturerNotification" WHERE "lecturerId"=$1', [item.lecturerId]);
      await lecturerDb.query('DELETE FROM "LecturerAccount" WHERE "lecturerId"=$1', [item.lecturerId]);
      await lecturerDb.query('DELETE FROM "Lecturer" WHERE id=$1', [item.lecturerId]);
    }
    for (const table of ['MobileFaceSession', 'MobileFaceDeviceKey', 'MobileFaceIdentity']) {
      await central.query(`DELETE FROM "${table}" WHERE "identityKey" LIKE $1`, [`${item.school}:${stamp}%`]);
    }
  }
}

async function main() {
  const app = await NestFactory.create(AppModule, { logger: ['error'] });
  app.getHttpAdapter().getInstance().set('trust proxy', 1);
  app.useGlobalPipes(new ValidationPipe({ transform: true, whitelist: true, forbidNonWhitelisted: true }));
  let central;
  try {
    await app.listen(0, '127.0.0.1');
    baseUrl = `http://127.0.0.1:${app.getHttpServer().address().port}`;
    central = await db('DATABASE_URL');
    const huce = await fixture(central, 'HUCE', 66);
    const hust = await fixture(central, 'HUST', 1);
    const session = await huce.openSession();
    const hustSession = await hust.openSession();
    const [normal, wrongFace, noBle, wrongRoom, oldGps, racing] = huce.users.slice(60);
    const teacher = await login(huce.school, huce.lecturerCode, 'lecturer');
    await Promise.all([...huce.users.slice(60), ...hust.users].map(async (user) => {
      const school = user === hust.users[0] ? 'HUST' : 'HUCE';
      user.jwt = await login(school, user.code);
    }));

    await test('school catalogue and student/lecturer auth guards', async () => {
      assert.deepEqual((await request('/schools')).map((school) => school.code).sort(), schools);
      await login('HUCE', normal.code, 'student', 'wrong-test-password', 401);
      await request('/students/home', { status: 401 });
      await request('/lecturers/home', { jwt: normal.jwt, status: 403 });
      const home = await request('/students/home', { jwt: hust.users[0].jwt });
      assert.equal(home.student.schoolCode, 'HUST');
    });

    await test('registered BLE without RSSI is accepted, and duplicate submissions write one row', async () => {
      const face = await verifyFace(normal, session);
      assert.equal(face.result.verified, true);
      const data = evidence(session, face.ticket, { bleEvidence: { ...ble(), rssi: undefined } });
      const attempts = await Promise.all([submit(normal, data), submit(normal, data)]);
      assert.ok(attempts.every((attempt) => attempt.scanState === 'success'));
      assert.equal((await records(huce, session, normal.id)).length, 1);
      await request(`${facePath}/complete`, { body: face.body, jwt: normal.jwt, status: 400 });
    });

    await test('a different synthetic face cannot create a successful attendance record', async () => {
      const face = await verifyFace(wrongFace, session, vector(100));
      assert.equal(face.result.verified, false);
      await submit(wrongFace, evidence(session, face.ticket), 400);
      assert.deepEqual(await records(huce, session, wrongFace.id), []);
    });

    for (const [name, user, overrides, reason] of [
      ['missing BLE', noBle, () => ({ bleEvidence: undefined }), 'BLE_NOT_FOUND'],
      ['BLE from a different room', wrongRoom, () => ({ bleEvidence: ble(beacons[1]) }), 'BLE_ROOM_MISMATCH'],
      ['stale GPS', oldGps, () => ({ gpsEvidence: { latitude: 21.03, longitude: 105.85, accuracyMeters: 8, capturedAt: new Date(Date.now() - 180000).toISOString() } }), 'INVALID_EVIDENCE'],
    ]) {
      await test(`${name} is saved for review instead of accepted`, async () => {
        const { ticket } = await verifyFace(user, session);
        const result = await submit(user, evidence(session, ticket, overrides()));
        assert.equal(result.scanState, 'flagged');
        assert.equal(result.reason, reason);
        assert.equal((await records(huce, session, user.id))[0].scanResult, 'flagged');
      });
    }

    await test('the second school can verify and store its own attendance', async () => {
      const user = hust.users[0];
      const { ticket } = await verifyFace(user, hustSession);
      assert.equal((await submit(user, evidence(hustSession, ticket))).scanState, 'success');
      assert.equal((await records(hust, hustSession, user.id))[0].scanResult, 'success');
    });

    await test('60 students in one class log in, verify and create 60 PostgreSQL rows', async () => {
      const users = huce.users.slice(0, 60);
      await Promise.all(users.map(async (user) => { user.jwt = await login(huce.school, user.code); }));
      const faces = await Promise.all(users.map((user) => verifyFace(user, session)));
      assert.ok(faces.every(({ result }) => result.verified));
      const results = await Promise.all(users.map((user, i) => submit(user, evidence(session, faces[i].ticket))));
      assert.ok(results.every((result) => result.scanState === 'success'));
      const count = await huce.studentDb.query(`SELECT count(*)::int AS total FROM "AttendanceRecord"
        WHERE "sessionId"=$1 AND "studentId"=ANY($2::int[]) AND "scanResult"='success'`, [session, users.map((u) => u.id)]);
      assert.equal(count.rows[0].total, 60);
    });

    await test('a scan already in flight cannot save after the lecturer closes the session', async () => {
      const { ticket } = await verifyFace(racing, session);
      const face = app.get(MobileFaceAuthService);
      const original = face.getVerified;
      const entered = Promise.withResolvers();
      const release = Promise.withResolvers();
      face.getVerified = async function (...args) {
        const result = await original.apply(this, args);
        if (args[0] === ticket.sessionId) {
          entered.resolve();
          await release.promise;
        }
        return result;
      };
      const pending = submit(racing, evidence(session, ticket));
      try {
        const phase = await Promise.race([
          entered.promise.then(() => 'entered'),
          pending.then(() => 'already-finished'),
        ]);
        assert.equal(phase, 'entered', 'Scan did not reach the verification checkpoint');
        const close = await request(`/lecturers/attendance-sessions/${session}/save`, {
          jwt: teacher, body: { records: [] }, status: 201,
        });
        assert.equal(close.session?.status?.code, 'closed');
      } finally {
        release.resolve();
        face.getVerified = original;
      }
      const result = await pending;
      const rows = await records(huce, session, racing.id);
      assert.equal(result.status, 'rejected_session_closed',
        `backend returned ${result.scanState ?? result.status} after close; PostgreSQL status: ${rows[0]?.scanResult}`);
      assert.notEqual(rows[0]?.scanResult, 'success');
      assert.equal((await records(huce, session, normal.id))[0].scanResult, 'success');
    });

    await test('a new scan is rejected after a session is closed', async () => {
      await request(facePath, { body: { sessionId: session }, jwt: normal.jwt, status: 400 });
    });
  } finally {
    await app.close();
    try {
      if (central) await clean(central);
    } finally {
      await Promise.allSettled(clients.map((client) => client.end()));
    }
  }
  console.log(`Summary: ${passed} passed, ${failed} failed`);
  if (failed) process.exitCode = 1;
}

main().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
