import 'package:flutter/material.dart';

class ClassPeriod {
  final int period;
  final TimeOfDay start;
  final TimeOfDay end;

  const ClassPeriod({
    required this.period,
    required this.start,
    required this.end,
  });

  String get startText => _formatTime(start);
  String get endText => _formatTime(end);
  String get rangeText => '$startText - $endText';

  static String _formatTime(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

class SaClassScheduleConfig {
  static const List<ClassPeriod> periods = [
    // Sáng
    ClassPeriod(
      period: 1,
      start: TimeOfDay(hour: 6, minute: 30),
      end: TimeOfDay(hour: 7, minute: 20),
    ),
    ClassPeriod(
      period: 2,
      start: TimeOfDay(hour: 7, minute: 25),
      end: TimeOfDay(hour: 8, minute: 15),
    ),
    ClassPeriod(
      period: 3,
      start: TimeOfDay(hour: 8, minute: 20),
      end: TimeOfDay(hour: 9, minute: 10),
    ),
    ClassPeriod(
      period: 4,
      start: TimeOfDay(hour: 9, minute: 20),
      end: TimeOfDay(hour: 10, minute: 10),
    ),
    ClassPeriod(
      period: 5,
      start: TimeOfDay(hour: 10, minute: 15),
      end: TimeOfDay(hour: 11, minute: 5),
    ),
    ClassPeriod(
      period: 6,
      start: TimeOfDay(hour: 11, minute: 10),
      end: TimeOfDay(hour: 12, minute: 0),
    ),
    // Chiều
    ClassPeriod(
      period: 7,
      start: TimeOfDay(hour: 12, minute: 30),
      end: TimeOfDay(hour: 13, minute: 20),
    ),
    ClassPeriod(
      period: 8,
      start: TimeOfDay(hour: 13, minute: 25),
      end: TimeOfDay(hour: 14, minute: 15),
    ),
    ClassPeriod(
      period: 9,
      start: TimeOfDay(hour: 14, minute: 20),
      end: TimeOfDay(hour: 15, minute: 10),
    ),
    ClassPeriod(
      period: 10,
      start: TimeOfDay(hour: 15, minute: 20),
      end: TimeOfDay(hour: 16, minute: 10),
    ),
    ClassPeriod(
      period: 11,
      start: TimeOfDay(hour: 16, minute: 15),
      end: TimeOfDay(hour: 17, minute: 5),
    ),
    ClassPeriod(
      period: 12,
      start: TimeOfDay(hour: 17, minute: 10),
      end: TimeOfDay(hour: 18, minute: 0),
    ),
    // Tối
    ClassPeriod(
      period: 13,
      start: TimeOfDay(hour: 18, minute: 15),
      end: TimeOfDay(hour: 19, minute: 5),
    ),
    ClassPeriod(
      period: 14,
      start: TimeOfDay(hour: 19, minute: 10),
      end: TimeOfDay(hour: 20, minute: 0),
    ),
    ClassPeriod(
      period: 15,
      start: TimeOfDay(hour: 20, minute: 5),
      end: TimeOfDay(hour: 20, minute: 55),
    ),
  ];

  static ClassPeriod ofPeriod(int period) {
    return periods.firstWhere(
      (p) => p.period == period,
      orElse: () => periods.first,
    );
  }

  /// Trả về chuỗi giờ cho dải tiết, ví dụ: "Tiết 7 - 9 (12:30 - 15:10)"
  static String formatPeriodRange(int startPeriod, int endPeriod) {
    final startItem = ofPeriod(startPeriod);
    final endItem = ofPeriod(endPeriod);
    if (startPeriod == endPeriod) {
      return 'Tiết $startPeriod (${startItem.rangeText})';
    }
    return 'Tiết $startPeriod - $endPeriod (${startItem.startText} - ${endItem.endText})';
  }
}
