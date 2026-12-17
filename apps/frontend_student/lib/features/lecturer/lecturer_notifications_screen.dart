import 'lecturer_controller.dart';
import '../portal_scope.dart';
import 'package:flutter/material.dart';
import 'lecturer_home_screen.dart';

enum LecturerNotificationKind { leaveRequest, lateRequest, attendanceAlert }

enum LecturerRequestDecision { pending, approved, rejected }

class LecturerNotificationEntry {
  final String id;
  final LecturerNotificationKind kind;
  final String studentName;
  final String studentCode;
  final String classCode;
  final String courseTitle;
  final String sessionLabel;
  final String title;
  final String reasonDetail;
  final String timeAgo;
  final String? attachmentName;
  bool isUnread;
  LecturerRequestDecision decision;

  LecturerNotificationEntry({
    required this.id,
    required this.kind,
    required this.studentName,
    required this.studentCode,
    required this.classCode,
    required this.courseTitle,
    required this.sessionLabel,
    required this.title,
    required this.reasonDetail,
    required this.timeAgo,
    this.attachmentName,
    this.isUnread = true,
    this.decision = LecturerRequestDecision.pending,
  });

  bool get isRequest =>
      kind == LecturerNotificationKind.leaveRequest ||
      kind == LecturerNotificationKind.lateRequest;
}

class LecturerNotificationsScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onOpenHome;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenProfile;

  const LecturerNotificationsScreen({
    super.key,
    this.onBack,
    this.onOpenHome,
    this.onOpenSchedule,
    this.onOpenAttendance,
    this.onOpenProfile,
  });

  @override
  State<LecturerNotificationsScreen> createState() =>
      _LecturerNotificationsScreenState();
}

class _LecturerNotificationsScreenState
    extends State<LecturerNotificationsScreen> {
  int _filterIndex = 0; // 0: Tất cả, 1: Duyệt đơn, 2: Điểm danh

  LecturerController get store => lecturerOf(context, watch: false);
  List<LecturerNotificationEntry> get _items => [
    for (final r in store.requests)
      LecturerNotificationEntry(
        id: '${r['id']}',
        kind: r['kind'] == 'late'
            ? LecturerNotificationKind.lateRequest
            : LecturerNotificationKind.leaveRequest,
        studentName: r['studentName'],
        studentCode: r['mssv'],
        classCode: r['classCode'],
        courseTitle: r['courseName'],
        sessionLabel: r['date'],
        title: r['kind'] == 'late' ? 'Xin tới muộn' : 'Xin nghỉ học',
        reasonDetail: r['reason'],
        timeAgo: r['date'],
        isUnread: r['status'] == 'pending',
        decision: switch (r['status']) {
          'approved' => LecturerRequestDecision.approved,
          'rejected' => LecturerRequestDecision.rejected,
          _ => LecturerRequestDecision.pending,
        },
      ),
    for (final n in store.notifications)
      LecturerNotificationEntry(
        id: '${n['id']}',
        kind: LecturerNotificationKind.attendanceAlert,
        studentName: '',
        studentCode: '',
        classCode: '',
        courseTitle: '',
        sessionLabel: '',
        title: n['title'],
        reasonDetail: n['body'],
        timeAgo:
            '${n['createdAt'].toString().split('T').first} • ${localTime(n['createdAt'])}',
        isUnread: n['isRead'] != true,
      ),
  ];
  Future<void> _read(List<LecturerNotificationEntry> items) async {
    try {
      for (final item in items) {
        if (item.isUnread && !item.isRequest) await store.markRead(item.id);
        if (!mounted) return;
      }
    } catch (e) {
      if (mounted) showMessage(context, displayError(e));
    }
  }

  Future<void> _decide(String id, bool approve) async {
    try {
      await store.decide(id, approve);
    } catch (e) {
      if (mounted) showMessage(context, displayError(e));
    }
  }

  void _openApprovalSheet(LecturerNotificationEntry entry) {
    final noteController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LecturerHomeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              14,
              16,
              MediaQuery.of(context).viewInsets.bottom + 18,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LecturerHomeColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: LecturerHomeColors.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        entry.classCode,
                        style: const TextStyle(
                          fontFamily: 'BeVietnamPro',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: LecturerHomeColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.courseTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'BeVietnamPro',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: LecturerHomeColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${entry.studentName} • ${entry.studentCode}',
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.sessionLabel,
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 12,
                    color: LecturerHomeColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LecturerHomeColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: LecturerHomeColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Giải trình của sinh viên',
                        style: TextStyle(
                          fontFamily: 'BeVietnamPro',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: LecturerHomeColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.reasonDetail,
                        style: const TextStyle(
                          fontFamily: 'BeVietnamPro',
                          fontSize: 13,
                          color: LecturerHomeColors.textPrimary,
                        ),
                      ),
                      if (entry.attachmentName != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.attach_file_rounded,
                              size: 14,
                              color: LecturerHomeColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              entry.attachmentName!,
                              style: const TextStyle(
                                fontFamily: 'BeVietnamPro',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: LecturerHomeColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteController,
                  decoration: InputDecoration(
                    hintText: 'Ghi chú phản hồi (không bắt buộc)...',
                    hintStyle: const TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 12,
                      color: LecturerHomeColors.textSecondary,
                    ),
                    filled: true,
                    fillColor: LecturerHomeColors.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: LecturerHomeColors.border,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: LecturerHomeColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (entry.decision == LecturerRequestDecision.pending)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            foregroundColor: LecturerHomeColors.dangerText,
                            side: const BorderSide(
                              color: LecturerHomeColors.danger,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            _decide(entry.id, false);
                            Navigator.pop(ctx);
                          },
                          child: const Text(
                            'Không duyệt',
                            style: TextStyle(
                              fontFamily: 'BeVietnamPro',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            backgroundColor: LecturerHomeColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            _decide(entry.id, true);
                            Navigator.pop(ctx);
                          },
                          child: const Text(
                            'Duyệt đơn',
                            style: TextStyle(
                              fontFamily: 'BeVietnamPro',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: entry.decision == LecturerRequestDecision.approved
                          ? LecturerHomeColors.successBg
                          : LecturerHomeColors.dangerBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      entry.decision == LecturerRequestDecision.approved
                          ? 'Đã duyệt đơn này'
                          : 'Đã từ chối đơn này',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'BeVietnamPro',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color:
                            entry.decision == LecturerRequestDecision.approved
                            ? LecturerHomeColors.successText
                            : LecturerHomeColors.dangerText,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    lecturerOf(context);
    final pendingRequestsCount = _items
        .where(
          (e) => e.isRequest && e.decision == LecturerRequestDecision.pending,
        )
        .length;

    final visibleItems = _items.where((e) {
      return switch (_filterIndex) {
        1 => e.isRequest,
        2 => !e.isRequest,
        _ => true,
      };
    }).toList();

    return Scaffold(
      backgroundColor: LecturerHomeColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            color: LecturerHomeColors.background,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(pendingRequestsCount),
                        Transform.translate(
                          offset: const Offset(0, -18),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildFilterBar(pendingRequestsCount),
                                const SizedBox(height: 12),
                                ...visibleItems.map(_buildNotificationCard),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildBottomNav(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(int pendingRequestsCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 34),
      decoration: const BoxDecoration(
        color: LecturerHomeColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onBack ?? widget.onOpenHome,
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Thông báo & Duyệt đơn',
                  style: TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  pendingRequestsCount > 0
                      ? '$pendingRequestsCount đơn nghỉ / tới muộn chờ duyệt'
                      : 'Không còn đơn chờ xử lý',
                  style: TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _read(_items),
            child: const Text(
              'Đã đọc hết',
              style: TextStyle(
                fontFamily: 'BeVietnamPro',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(int pendingRequestsCount) {
    final labels = ['Tất cả', 'Duyệt đơn ($pendingRequestsCount)', 'Điểm danh'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LecturerHomeColors.border),
      ),
      child: Row(
        children: List.generate(labels.length, (idx) {
          final active = _filterIndex == idx;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _filterIndex = idx),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: active
                      ? LecturerHomeColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  labels[idx],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active
                        ? Colors.white
                        : LecturerHomeColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNotificationCard(LecturerNotificationEntry item) {
    final isPendingRequest =
        item.isRequest && item.decision == LecturerRequestDecision.pending;

    Color statusBg = LecturerHomeColors.primarySoft;
    Color statusFg = LecturerHomeColors.primary;
    String statusLabel = 'Thông báo';

    if (item.decision == LecturerRequestDecision.approved) {
      statusBg = LecturerHomeColors.successBg;
      statusFg = LecturerHomeColors.successText;
      statusLabel = 'Đã duyệt';
    } else if (item.decision == LecturerRequestDecision.rejected) {
      statusBg = LecturerHomeColors.dangerBg;
      statusFg = LecturerHomeColors.dangerText;
      statusLabel = 'Không duyệt';
    } else if (item.isRequest) {
      statusBg = LecturerHomeColors.warningBg;
      statusFg = LecturerHomeColors.warningText;
      statusLabel = 'Chờ duyệt';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LecturerHomeColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isUnread
              ? LecturerHomeColors.primary.withValues(alpha: 0.45)
              : LecturerHomeColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (item.isUnread)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: const BoxDecoration(
                    color: LecturerHomeColors.danger,
                    shape: BoxShape.circle,
                  ),
                ),
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: LecturerHomeColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontFamily: 'BeVietnamPro',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: statusFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${item.studentName} (${item.studentCode}) • ${item.sessionLabel}',
            style: const TextStyle(
              fontFamily: 'BeVietnamPro',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: LecturerHomeColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.reasonDetail,
            style: const TextStyle(
              fontFamily: 'BeVietnamPro',
              fontSize: 12.5,
              color: LecturerHomeColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.timeAgo,
                style: const TextStyle(
                  fontFamily: 'BeVietnamPro',
                  fontSize: 11,
                  color: LecturerHomeColors.textSecondary,
                ),
              ),
              if (item.isRequest)
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: LecturerHomeColors.primary,
                  ),
                  onPressed: () => _openApprovalSheet(item),
                  child: Text(
                    isPendingRequest ? 'Xem & duyệt đơn >' : 'Xem chi tiết >',
                    style: const TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: LecturerHomeColors.primary,
                  ),
                  onPressed: () async {
                    await _read([item]);
                    if (mounted) widget.onOpenAttendance?.call();
                  },
                  child: const Text(
                    'Mở điểm danh >',
                    style: TextStyle(
                      fontFamily: 'BeVietnamPro',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    const currentTab = 0;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, 'Trang chủ'),
      (Icons.calendar_today_outlined, Icons.calendar_today_rounded, 'Lịch'),
      (
        Icons.qr_code_scanner_rounded,
        Icons.qr_code_scanner_rounded,
        'Điểm danh',
      ),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Hồ sơ'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: LecturerHomeColors.surface,
        border: Border(top: BorderSide(color: LecturerHomeColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(items.length, (index) {
              final active = currentTab == index;
              final item = items[index];
              final color = active
                  ? LecturerHomeColors.primary
                  : LecturerHomeColors.textSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (index == 0) widget.onOpenHome?.call();
                    if (index == 1) widget.onOpenSchedule?.call();
                    if (index == 2) widget.onOpenAttendance?.call();
                    if (index == 3) widget.onOpenProfile?.call();
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(active ? item.$2 : item.$1, size: 21, color: color),
                      const SizedBox(height: 3),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontFamily: 'BeVietnamPro',
                          fontSize: 11,
                          color: color,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
