import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_student/features/student_home/widgets/student_home_dashboard.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('manual BLE rescan is disabled during attendance', (
    tester,
  ) async {
    final allowRuntimeFetching = GoogleFonts.config.allowRuntimeFetching;
    GoogleFonts.config.allowRuntimeFetching = false;
    addTearDown(() {
      GoogleFonts.config.allowRuntimeFetching = allowRuntimeFetching;
    });

    var rescans = 0;
    Future<void> pumpDashboard({required bool submitting}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudentHomeDashboard(
              homeData: null,
              fullName: 'Sinh viên kiểm thử',
              initials: 'SV',
              studentCode: 'TESTSV',
              className: 'Test',
              schoolName: 'HUCE',
              unreadAnnouncementCount: 0,
              isLoading: false,
              errorMessage: null,
              showRoomSignal: true,
              isNearbyRoomScanning: false,
              nearbyRoomEvidence: null,
              nearbyRoomError: null,
              isAttendanceSubmitting: submitting,
              onRefresh: () async {},
              onRescanNearbyRoom: () => rescans++,
              onAttend: (_) {},
              onOpenSchedule: () {},
              onOpenNotifications: () {},
              onOpenProfile: () {},
            ),
          ),
        ),
      );
    }

    final rescanButton = find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == 'Quét lại',
    );
    await pumpDashboard(submitting: true);
    expect(tester.widget<IconButton>(rescanButton).onPressed, isNull);

    await pumpDashboard(submitting: false);
    await tester.tap(rescanButton);
    expect(rescans, 1);
  });
}
