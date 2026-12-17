class LecturerPeriodSlot {
  final int period;
  final String startText;
  final String endText;

  const LecturerPeriodSlot({
    required this.period,
    required this.startText,
    required this.endText,
  });
}

class LecturerPeriodsConfig {
  static const List<LecturerPeriodSlot> periods = [
    LecturerPeriodSlot(period: 1, startText: '06:30', endText: '07:20'),
    LecturerPeriodSlot(period: 2, startText: '07:25', endText: '08:15'),
    LecturerPeriodSlot(period: 3, startText: '08:20', endText: '09:10'),
    LecturerPeriodSlot(period: 4, startText: '09:20', endText: '10:10'),
    LecturerPeriodSlot(period: 5, startText: '10:15', endText: '11:05'),
    LecturerPeriodSlot(period: 6, startText: '11:10', endText: '12:00'),
    LecturerPeriodSlot(period: 7, startText: '12:30', endText: '13:20'),
    LecturerPeriodSlot(period: 8, startText: '13:25', endText: '14:15'),
    LecturerPeriodSlot(period: 9, startText: '14:20', endText: '15:10'),
    LecturerPeriodSlot(period: 10, startText: '15:20', endText: '16:10'),
    LecturerPeriodSlot(period: 11, startText: '16:15', endText: '17:05'),
    LecturerPeriodSlot(period: 12, startText: '17:10', endText: '18:00'),
    LecturerPeriodSlot(period: 13, startText: '18:15', endText: '19:05'),
    LecturerPeriodSlot(period: 14, startText: '19:10', endText: '20:00'),
    LecturerPeriodSlot(period: 15, startText: '20:05', endText: '20:55'),
  ];

  static LecturerPeriodSlot ofPeriod(int period) {
    return periods.firstWhere(
      (p) => p.period == period,
      orElse: () => periods.first,
    );
  }

  static String formatClockRange(int startPeriod, int endPeriod) {
    final start = ofPeriod(startPeriod).startText;
    final end = ofPeriod(endPeriod).endText;
    return '$start - $end';
  }

  static String formatRange(int startPeriod, int endPeriod) {
    final clock = formatClockRange(startPeriod, endPeriod);
    return 'Tiết $startPeriod - $endPeriod ($clock)';
  }
}
