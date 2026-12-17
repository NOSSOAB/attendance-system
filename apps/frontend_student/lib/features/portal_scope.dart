import 'dart:async';
import 'package:flutter/material.dart';
import '../core/api/portal_api.dart';
import '../core/auth/auth_session_controller.dart';
import '../shared/models/auth_session_model.dart';
import '../shared/models/school_model.dart';

String displayError(Object error) {
  if (error is TimeoutException) {
    return 'Máy chủ phản hồi quá chậm. Vui lòng thử lại.';
  }
  return error.toString().replaceFirst('Exception: ', '');
}

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String localTime(dynamic iso) {
  final d = DateTime.tryParse(
    iso?.toString() ?? '',
  )?.toUtc().add(const Duration(hours: 7));
  return d == null
      ? '—'
      : '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

DateTime schoolNow() => DateTime.now().toUtc().add(const Duration(hours: 7));
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// One controller per authenticated session. A late response never replaces a newer refresh.
abstract class PortalController extends ChangeNotifier {
  PortalController(this.session, this.school, this.api);
  final AuthSessionModel session;
  final SchoolModel school;
  final PortalApi api;
  bool loading = true, disposed = false;
  String? error;
  int _version = 0;
  bool get ready;
  List<Json> notifications = [];
  int get unread => notifications.where((n) => n['isRead'] != true).length;
  Future<VoidCallback> load();

  // Each optional section can fail or time out without blocking attendance.
  Map<String, Future<void> Function()> sections(
    void Function(VoidCallback) apply,
  );
  final _missing = <String>{};
  String? get warning =>
      _missing.isEmpty ? null : 'Chưa cập nhật: ${_missing.join(', ')}.';

  Future<void> _loadSections(int version) async {
    bool current() => !disposed && version == _version;
    final jobs = sections((apply) {
      if (current()) apply();
    });
    await Future.wait(
      jobs.entries.map((entry) async {
        try {
          await entry.value();
          if (current()) _missing.remove(entry.key);
        } catch (_) {
          if (current()) _missing.add(entry.key);
        }
        if (current()) changed();
      }),
    );
  }

  Future<void> refresh() async {
    if (disposed) return;
    final version = ++_version;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final apply = await load();
      if (!disposed && version == _version) {
        apply();
        loading = false;
        changed();
        unawaited(_loadSections(version));
      }
    } catch (e) {
      if (!disposed && version == _version) error = displayError(e);
    } finally {
      if (!disposed && version == _version) {
        loading = false;
        notifyListeners();
      }
    }
  }

  void changed() {
    if (!disposed) notifyListeners();
  }

  void logout() => AuthSessionController.instance.expire(session.accessToken);
  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

class PortalScope extends InheritedNotifier<PortalController> {
  const PortalScope({
    required PortalController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);
  static T of<T extends PortalController>(
    BuildContext context, {
    bool watch = true,
  }) {
    final scope = watch
        ? context.dependOnInheritedWidgetOfExactType<PortalScope>()
        : context.getInheritedWidgetOfExactType<PortalScope>();
    return scope!.notifier! as T;
  }
}
