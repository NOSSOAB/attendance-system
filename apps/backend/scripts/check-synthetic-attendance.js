/**
 * Local-only end-to-end check. Uses isolated *_e2e PostgreSQL databases and
 * generated face vectors/keys. Never point this script at real student data.
 *
 * Start the backend with the same database URLs, MOBILE_FACE_AUTH_ENABLED=true,
 * and an ESP32-C6 registry, then run this script with E2E_BASE_URL and the
 * five database URLs plus E2E_STUDENT_ID, E2E_STUDENT_PASSWORD and
 * E2E_LECTURER_PASSWORD in the environment. Use the seeded test accounts.
 */
const assert = require('node:assert/strict');
const { createCipheriv, createHash, generateKeyPairSync, sign } = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const { Client } = require('pg');

const baseUrl = process.env.E2E_BASE_URL ?? 'http://127.0.0.1:3008';
const url = new URL(baseUrl);
assert.ok(['127.0.0.1', 'localhost'].includes(url.hostname), 'Only a local API is allowed');

const dbNames = [
  'DATABASE_URL', 'HUCE_STUDENT_DATABASE_URL', 'HUCE_LECTURER_DATABASE_URL',
  'HUST_STUDENT_DATABASE_URL', 'HUST_LECTURER_DATABASE_URL',
];
for (const name of dbNames) {
  const value = process.env[name];
  assert.ok(value, `${name} is required`);
  const parsed = new URL(value);
  assert.ok(['127.0.0.1', 'localhost'].includes(parsed.hostname), `${name} must be local`);
  assert.ok(parsed.pathname.endsWith('_e2e'), `${name} must end in _e2e`);
}

const registryFile = path.resolve(__dirname, '../../../firmware/esp32-c6/ble_device_registry.local.json');
const [device] = JSON.parse(fs.readFileSync(registryFile, 'utf8'));
assert.ok(device && device.keyHex && device.roomId);
const studentId = process.env.E2E_STUDENT_ID;
const studentPassword = process.env.E2E_STUDENT_PASSWORD;
const lecturerPassword = process.env.E2E_LECTURER_PASSWORD;
assert.ok(studentId && studentPassword && lecturerPassword,
  'Set E2E_STUDENT_ID, E2E_STUDENT_PASSWORD and E2E_LECTURER_PASSWORD');
const identity = 'SYNTHETIC_FACE_' + studentId;
const embedding = [1, ...Array(127).fill(0)];

async function api(route, method = 'GET', token, body) {
  const response = await fetch(`${baseUrl}${route}`, {
    method,
    headers: {
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...(body ? { 'Content-Type': 'application/json' } : {}),
    },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  const result = await response.json();
  return { status: response.status, body: result };
}

async function database(connectionString, callback) {
  const client = new Client({ connectionString });
  await client.connect();
  try { return await callback(client); } finally { await client.end(); }
}

function sha256(value) {
  return createHash('sha256').update(value).digest('base64url');
}

function canonicalLiveness(proof) {
  return [proof.actions.join(','), proof.completedAt, proof.frameCount.toString(),
    proof.blinkPeak.toFixed(6), proof.smilePeak.toFixed(6), proof.turnPeak.toFixed(6),
    proof.neutralBlinkMax.toFixed(6), proof.neutralSmileMax.toFixed(6),
    proof.neutralTurnMax.toFixed(6)].join('|');
}

function c6Token() {
  const nonce = Buffer.alloc(12);
  nonce.writeUInt32LE(parseInt(device.deviceId, 16), 0);
  nonce.writeUInt32LE(Math.floor(Date.now() / 1000), 4);
  nonce.writeUInt32LE(0x01020304, 8);
  const clear = nonce.subarray(0, 4);
  const cipher = createCipheriv('aes-128-gcm', Buffer.from(device.keyHex, 'hex'), nonce, {
    authTagLength: 8,
  });
  const encrypted = Buffer.concat([cipher.update(clear), cipher.final()]);
  return Buffer.concat([Buffer.from('ffff', 'hex'), nonce, encrypted, cipher.getAuthTag()]).toString('base64');
}

function faceCompleteBody(ticket, keyPair, vector = embedding) {
  const publicKey = keyPair.publicKey.export({ format: 'der', type: 'spki' }).toString('base64');
  const livenessProof = {
    actions: ticket.livenessActions,
    completedAt: new Date().toISOString(),
    frameCount: 14,
    blinkPeak: 0.7,
    smilePeak: 0.65,
    turnPeak: 0.4,
    neutralBlinkMax: 0.1,
    neutralSmileMax: 0.1,
    neutralTurnMax: 0.08,
  };
  const payload = `${ticket.sessionId}.${ticket.nonce}.${ticket.modelId}.${sha256(JSON.stringify(vector))}.${sha256(canonicalLiveness(livenessProof))}`;
  return {
    protocolVersion: 3,
    sessionId: ticket.sessionId,
    nonce: ticket.nonce,
    embedding: vector,
    publicKey,
    signature: sign('sha256', Buffer.from(payload), keyPair.privateKey).toString('base64'),
    livenessProof,
  };
}

async function assertStatus(route, method, token, body, expected) {
  const result = await api(route, method, token, body);
  assert.equal(result.status, expected, `${method} ${route}: ${JSON.stringify(result.body)}`);
  return result.body;
}

async function provisionSyntheticFace(schoolCode) {
  const tenant = process.env[`${schoolCode}_STUDENT_DATABASE_URL`];
  await database(tenant, async (client) => {
    const result = await client.query(
      'UPDATE "Student" SET "faceIdentityKey"=$1 WHERE "mssv"=$2 RETURNING id',
      [identity, studentId],
    );
    assert.equal(result.rowCount, 1);
  });
  await database(process.env.DATABASE_URL, async (client) => {
    await client.query(`INSERT INTO "MobileFaceIdentity"
      ("identityKey", "modelId", "meanEmbedding", "embeddingDimension", "threshold", "updatedAt")
      VALUES ($1, $2, $3::jsonb, 128, 0.62, now())
      ON CONFLICT ("identityKey", "modelId") DO UPDATE SET
      "meanEmbedding"=EXCLUDED."meanEmbedding", "isActive"=true, "updatedAt"=now()`,
      [`${schoolCode}:${identity}`, 'opencv_sface_2021dec_v1', JSON.stringify(embedding)]);
  });
}

async function resetSyntheticState(schoolCode) {
  const key = `${schoolCode}:${identity}`;
  await database(process.env.DATABASE_URL, async (client) => {
    await client.query('DELETE FROM "MobileFaceSession" WHERE "identityKey"=$1', [key]);
    await client.query('DELETE FROM "MobileFaceDeviceKey" WHERE "identityKey"=$1', [key]);
    await client.query('DELETE FROM "MobileFaceIdentity" WHERE "identityKey"=$1', [key]);
  });
  await database(process.env[`${schoolCode}_STUDENT_DATABASE_URL`], async (client) => {
    const sessions = await client.query(`SELECT a.id FROM "AttendanceSession" a
      JOIN "Schedule" s ON s.id=a."scheduleId"
      JOIN "Course" c ON c.id=s."courseId"
      WHERE c.code='AI101' AND a."attendanceDate"::date=CURRENT_DATE
      ORDER BY a.id DESC`);
    assert.ok(sessions.rowCount >= 1, `${schoolCode}: expected an AI101 session today`);
    const sessionId = sessions.rows[0].id;
    const student = await client.query('SELECT id FROM "Student" WHERE "mssv"=$1', [studentId]);
    assert.equal(student.rowCount, 1);
    await client.query('DELETE FROM "AttendanceRecord" WHERE "sessionId"=ANY($1::int[]) AND "studentId"=$2',
      [sessions.rows.map((item) => item.id), student.rows[0].id]);
    await client.query(`UPDATE "AttendanceSession" SET "status"='closed', "updatedAt"=now()
      WHERE id=ANY($1::int[])`, [sessions.rows.map((item) => item.id)]);
    await client.query(`UPDATE "AttendanceSession" SET "status"='open',
      "openedAt"=now()-interval '1 minute', "lateAt"=now()+interval '10 minutes',
      "closesAt"=now()+interval '25 minutes', "updatedAt"=now() WHERE id=$1`, [sessionId]);
  });
}

async function checkSchool(schoolCode) {
  await resetSyntheticState(schoolCode);
  const studentLogin = await assertStatus('/auth/login', 'POST', null, {
    schoolCode, role: 'student', identifier: studentId, password: studentPassword,
  }, 201);
  const lecturerLogin = await assertStatus('/auth/login', 'POST', null, {
    schoolCode, role: 'lecturer', identifier: 'GV002', password: lecturerPassword,
  }, 201);
  const studentToken = studentLogin.accessToken;
  const lecturerToken = lecturerLogin.accessToken;
  const studentHome = await assertStatus('/students/home', 'GET', studentToken, null, 200);
  const session = studentHome.todaySchedules.find((item) => item.canAttend && item.sessionId);
  assert.ok(session, `${schoolCode}: no open attendance session`);
  assert.equal(studentHome.student.schoolCode, schoolCode);
  await assertStatus('/students/schedule?view=day', 'GET', studentToken, null, 200);
  await assertStatus('/students/attendance-history', 'GET', studentToken, null, 200);
  await assertStatus('/lecturers/home', 'GET', lecturerToken, null, 200);
  await assertStatus('/lecturers/classes', 'GET', lecturerToken, null, 200);

  const roleIsolation = await api('/students/home', 'GET', lecturerToken);
  assert.equal(roleIsolation.status, 403);

  const ticketRoute = '/students/attendance/mobile-face-session';
  const completeRoute = `${ticketRoute}/complete`;
  const scanRoute = '/students/attendance/scan';
  const keyPair = generateKeyPairSync('ec', { namedCurve: 'prime256v1' });

  const missingTemplate = await api(ticketRoute, 'POST', studentToken, { sessionId: session.sessionId });
  assert.equal(missingTemplate.status, 400, 'Expected missing profile face template before provisioning');
  await provisionSyntheticFace(schoolCode);

  const wrongTicket = await assertStatus(ticketRoute, 'POST', studentToken, { sessionId: session.sessionId }, 201);
  const wrongVector = [0, 1, ...Array(126).fill(0)];
  const wrongFace = await assertStatus(completeRoute, 'POST', studentToken,
    faceCompleteBody(wrongTicket, keyPair, wrongVector), 201);
  assert.equal(wrongFace.verified, false, 'A different face must not verify');
  const nowForRejectedFace = new Date().toISOString();
  const rejectedFaceScan = await api(scanRoute, 'POST', studentToken, {
    sessionId: session.sessionId,
    mobileFaceSessionId: wrongTicket.sessionId,
    bleEvidence: {
      c6Token: c6Token(), isMock: false, rssi: -110,
      scannedAt: nowForRejectedFace, scanDurationMs: 6500,
    },
    faceEvidence: { verified: true, score: 0, verifiedAt: nowForRejectedFace },
    gpsEvidence: {
      latitude: 21.0285, longitude: 105.8542, accuracyMeters: 8,
      capturedAt: nowForRejectedFace,
    },
  });
  assert.equal(rejectedFaceScan.status, 400, 'A failed face must not create attendance');

  async function verifyFace() {
    const ticket = await assertStatus(ticketRoute, 'POST', studentToken, { sessionId: session.sessionId }, 201);
    const completion = faceCompleteBody(ticket, keyPair);
    const face = await assertStatus(completeRoute, 'POST', studentToken, completion, 201);
    assert.equal(face.verified, true, `${schoolCode}: face should match provisioned synthetic vector`);
    const replay = await api(completeRoute, 'POST', studentToken, completion);
    assert.equal(replay.status, 400, 'One-use face challenge must reject replay');
    return { ticket, face };
  }

  let { ticket, face } = await verifyFace();
  const evidence = () => {
    const now = new Date().toISOString();
    return {
      sessionId: session.sessionId,
      mobileFaceSessionId: ticket.sessionId,
      bleEvidence: {
        c6Token: c6Token(), isMock: false, rssi: -110,
        scannedAt: now, scanDurationMs: 6500,
      },
      faceEvidence: { verified: true, score: face.similarity, verifiedAt: now },
      gpsEvidence: { latitude: 21.0285, longitude: 105.8542, accuracyMeters: 8, capturedAt: now },
    };
  };

  if (schoolCode === 'HUST') {
    const invalid = evidence();
    invalid.bleEvidence.c6Token = 'A'.repeat(35) + '=';
    const flagged = await assertStatus(scanRoute, 'POST', studentToken, invalid, 201);
    assert.equal(flagged.scanState, 'flagged', 'Bad BLE must not create successful attendance');
    ({ ticket, face } = await verifyFace());
  }

  const accepted = await assertStatus(scanRoute, 'POST', studentToken, evidence(), 201);
  assert.equal(accepted.scanState, 'success', `${schoolCode}: attendance failed`);
  const duplicate = await assertStatus(scanRoute, 'POST', studentToken, evidence(), 201);
  assert.equal(duplicate.scanState, 'success', 'Idempotent retry should preserve success');
  const history = await assertStatus('/students/attendance-history', 'GET', studentToken, null, 200);
  assert.ok(JSON.stringify(history).includes('AI101'), `${schoolCode}: attendance missing from history`);
  await assertStatus('/lecturers/classes', 'GET', lecturerToken, null, 200);
  console.log(`${schoolCode}: login, role, schedule, face challenge/replay, BLE, attendance, history PASS`);
}

(async () => {
  for (const schoolCode of ['HUCE', 'HUST']) await checkSchool(schoolCode);
  console.log('Synthetic end-to-end checks PASS');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
