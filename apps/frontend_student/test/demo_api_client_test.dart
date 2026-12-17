import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_student/core/demo/demo_api_client.dart';

void main() {
  final client = DemoApiClient.instance;
  Uri demo(String path) => Uri.parse('https://offline-demo.invalid$path');

  test(
    'student FE flow works with local data and changes attendance state',
    () async {
      final schools = await client.get(demo('/schools'));
      expect(schools.statusCode, 200);
      expect(jsonDecode(schools.body), isA<List>());

      final login = await client.post(
        demo('/auth/login'),
        body: jsonEncode({
          'role': 'student',
          'schoolCode': 'HUCE',
          'identifier': '9000001',
          'password': 'demo-only',
        }),
      );
      expect(login.statusCode, 200);
      expect(jsonDecode(login.body)['accessToken'], 'offline-demo-student');

      final before = jsonDecode(
        (await client.get(demo('/students/home'))).body,
      );
      expect(before['todaySchedules'][0]['canAttend'], true);
      client.markStudentAttendance();
      final after = jsonDecode((await client.get(demo('/students/home'))).body);
      expect(after['todaySchedules'][0]['canAttend'], false);
      expect(after['todaySchedules'][0]['status'], 'checked_in');

      final schedule = await client.get(
        demo('/students/schedule?view=week&date=2026-11-17'),
      );
      expect(jsonDecode(schedule.body)['items'], hasLength(2));
    },
  );

  test('lecturer can browse classes and mutate a fake session', () async {
    final home = jsonDecode((await client.get(demo('/lecturers/home'))).body);
    expect(home['classesPreview'], hasLength(2));
    final before = jsonDecode(
      (await client.get(demo('/lecturers/classes/12'))).body,
    );
    expect(before['currentSession'], isNull);

    final created = await client.post(
      demo('/lecturers/classes/12/attendance-sessions'),
      body: jsonEncode({'durationMinutes': 30}),
    );
    expect(created.statusCode, 201);
    final open = jsonDecode(
      (await client.get(demo('/lecturers/classes/12'))).body,
    );
    expect(open['currentSession']['status']['code'], 'open');

    final saved = await client.post(
      demo('/lecturers/attendance-sessions/1012/save'),
      body: jsonEncode({'records': <Object>[]}),
    );
    expect(saved.statusCode, 200);
    final closed = jsonDecode(
      (await client.get(demo('/lecturers/classes/12'))).body,
    );
    expect(closed['currentSession']['status']['code'], 'closed');
    expect(
      jsonDecode(
        (await client.get(demo('/lecturers/statistics'))).body,
      )['classStatistics'],
      hasLength(2),
    );
  });

  test(
    'HUCE and HUST keep independent attendance and class sessions',
    () async {
      final hustLogin = await client.post(
        demo('/auth/login'),
        body: jsonEncode({
          'role': 'student',
          'schoolCode': 'HUST',
          'identifier': '9000001',
          'password': 'demo-only',
        }),
      );
      expect(hustLogin.statusCode, 200);
      final hustBefore = jsonDecode(
        (await client.get(demo('/students/home'))).body,
      );
      expect(hustBefore['student']['schoolCode'], 'HUST');
      expect(hustBefore['todaySchedules'][0]['canAttend'], true);
      expect(
        jsonDecode(
          (await client.get(demo('/lecturers/classes/12'))).body,
        )['currentSession'],
        isNull,
      );

      client.markStudentAttendance();
      await client.post(demo('/lecturers/classes/12/attendance-sessions'));
      final hustOpen = jsonDecode(
        (await client.get(demo('/lecturers/classes/12'))).body,
      );
      expect(hustOpen['currentSession']['status']['code'], 'open');

      await client.post(
        demo('/auth/login'),
        body: jsonEncode({
          'role': 'student',
          'schoolCode': 'HUCE',
          'identifier': '9000001',
          'password': 'demo-only',
        }),
      );
      final huce = jsonDecode((await client.get(demo('/students/home'))).body);
      expect(huce['student']['schoolCode'], 'HUCE');
      expect(huce['todaySchedules'][0]['canAttend'], false);
      final huceClass = jsonDecode(
        (await client.get(demo('/lecturers/classes/12'))).body,
      );
      expect(huceClass['currentSession']['status']['code'], 'closed');

      final invalidSchool = await client.post(
        demo('/auth/login'),
        body: jsonEncode({
          'role': 'student',
          'schoolCode': 'OTHER',
          'identifier': '9000001',
          'password': 'demo-only',
        }),
      );
      expect(invalidSchool.statusCode, 400);
      expect(client.schoolCode, 'HUCE');
    },
  );

  test('unknown path fails inside the demo client', () async {
    final response = await client.get(
      Uri.parse('https://any-host.invalid/no-such-route'),
    );
    expect(response.statusCode, 404);
  });
}
