import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../shared/models/student_home_model.dart';
import '../attendance/attendance_signals.dart';
import '../config/api_config.dart';
import 'app_http_client.dart';

class StudentHomeApiService {
  final String accessToken;

  final http.Client? client;
  const StudentHomeApiService({required this.accessToken, this.client});

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $accessToken',
    'Content-Type': 'application/json',
  };

  Future<StudentHomeModel> getHomeOverview({
    required String schoolCode,
    required String mssv,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/students/home');

    final response = await AppHttpClient.shared.get(uri, headers: _headers);
    final payload = _decodePayload(response.body);

    if (response.statusCode != 200) {
      throw Exception(_resolveErrorMessage(payload, response.statusCode));
    }

    if (payload is! Map<String, dynamic>) {
      throw Exception('Dữ liệu trang chủ không hợp lệ');
    }

    return StudentHomeModel.fromJson(payload);
  }

  Future<AttendanceSubmissionResult> scanAttendance({
    required String schoolCode,
    required String mssv,
    required int sessionId,
    String? faceSessionId,
    String? faceSessionToken,
    String? faceShard,
    String? mobileFaceSessionId,
    required AttendanceSignals signals,
    required double? faceScore,
    required DateTime faceVerifiedAt,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/students/attendance/scan');
    try {
      final payload = await _post(
        uri,
        body: {
          'sessionId': sessionId,
          if (mobileFaceSessionId != null)
            'mobileFaceSessionId': mobileFaceSessionId
          else ...{
            'faceSessionId': faceSessionId,
            'faceSessionToken': faceSessionToken,
            'faceShard': faceShard,
          },
          ...signals.toJson(),
          'faceEvidence': {
            'verified': true,
            'score': faceScore,
            'verifiedAt': faceVerifiedAt.toUtc().toIso8601String(),
          },
        },
      );

      return AttendanceSubmissionResult.fromJson(payload);
    } catch (e) {
      if (e is! TimeoutException &&
          e is! http.ClientException &&
          e is! FormatException) {
        rethrow;
      }
      // A lost response does not imply a failed write. Only read back this
      // student's record for the same session. Never repeat the submission.
      try {
        final response = await (client ?? AppHttpClient.shared).get(
          Uri.parse(
            '${ApiConfig.baseUrl}/students/attendance-history/$sessionId',
          ),
          headers: _headers,
        );
        if (response.statusCode == 200) {
          final record = jsonDecode(response.body);
          final code = record['status']?['code'];
          if (record['sessionId'] == sessionId &&
              (code == 'present' || code == 'late')) {
            return AttendanceSubmissionResult(
              status: code,
              message: 'Máy chủ đã ghi nhận điểm danh.',
              canRetry: false,
            );
          }
        }
      } on SessionExpiredException {
        rethrow;
      } catch (_) {
        // The read-back can fail during the same outage.
      }
      throw Exception(
        'Chưa xác nhận được kết quả. Kiểm tra lịch sử khi có mạng trở lại.',
      );
    }
  }

  Future<List<StudentScheduleItemModel>> getSchedule({
    required String schoolCode,
    required String mssv,
    required String view,
    required String date,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/students/schedule',
    ).replace(queryParameters: {'view': view, 'date': date});

    final response = await AppHttpClient.shared.get(uri, headers: _headers);
    final payload = _decodePayload(response.body);

    if (response.statusCode != 200) {
      throw Exception(_resolveErrorMessage(payload, response.statusCode));
    }

    if (payload is! Map<String, dynamic>) {
      throw Exception('Dữ liệu lịch học không hợp lệ');
    }

    return (payload['items'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(StudentScheduleItemModel.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> _post(
    Uri uri, {
    required Map<String, Object?> body,
  }) async {
    final response = await (client ?? AppHttpClient.shared).post(
      uri,
      headers: _headers,
      body: jsonEncode(body),
    );
    final payload = _decodePayload(response.body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_resolveErrorMessage(payload, response.statusCode));
    }

    if (payload is! Map<String, dynamic>) {
      throw Exception('Phản hồi điểm danh không hợp lệ');
    }

    return payload;
  }

  Object? _decodePayload(String body) {
    if (body.isEmpty) {
      return null;
    }

    return jsonDecode(body) as Object?;
  }

  String _resolveErrorMessage(Object? payload, int statusCode) {
    if (payload is Map<String, dynamic>) {
      final message = payload['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
      if (message is List && message.isNotEmpty) {
        final first = message.first;
        if (first is String && first.trim().isNotEmpty) {
          return first;
        }
      }
    }

    return 'Không xử lý được yêu cầu (mã $statusCode)';
  }
}

class AttendanceSubmissionResult {
  final String status;
  final String message;
  final bool canRetry;

  const AttendanceSubmissionResult({
    required this.status,
    required this.message,
    required this.canRetry,
  });

  bool get isAccepted => status == 'present' || status == 'late';

  factory AttendanceSubmissionResult.fromJson(Map<String, dynamic> json) {
    return AttendanceSubmissionResult(
      status: json['status'] as String? ?? json['scanState'] as String? ?? '',
      message:
          json['message'] as String? ??
          'Máy chủ không trả về kết quả điểm danh hợp lệ',
      canRetry: json['canRetry'] as bool? ?? false,
    );
  }
}
