import 'package:flutter/material.dart';
import 'sa_periods.dart';
import 'sa_theme.dart';

enum NotificationCategory { all, attendance, leaveRequest, scheduleSync }

class SaNotificationItem {
  final String id;
  final NotificationCategory category;
  final String title;
  final String message;
  final String timeAgo;
  final String? scheduleContext;
  final String badgeText;
  final Color badgeBg;
  final Color badgeColor;
  final IconData icon;
  bool isRead;

  SaNotificationItem({
    required this.id,
    required this.category,
    required this.title,
    required this.message,
    required this.timeAgo,
    this.scheduleContext,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeColor,
    required this.icon,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  final VoidCallback? onOpenAttendance;
  final VoidCallback? onOpenLeaveRequest;
  final VoidCallback? onOpenSchedule;

  const NotificationsScreen({
    super.key,
    this.onOpenAttendance,
    this.onOpenLeaveRequest,
    this.onOpenSchedule,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationCategory _selectedCategory = NotificationCategory.all;
  bool _onlyUnread = false;

  late final List<SaNotificationItem> _items = [
    SaNotificationItem(
      id: 'notif_1',
      category: NotificationCategory.attendance,
      title: 'Đang mở điểm danh ca học hiện tại',
      message:
          'Lớp HP 65KD1 (XD201 - Kết cấu Bê tông Cốt thép 1) đã mở xác thực điểm danh tại Phòng 302-H1.',
      timeAgo: 'Vừa xong',
      scheduleContext: SaClassScheduleConfig.formatPeriodRange(1, 3),
      badgeText: 'Điểm danh',
      badgeBg: SaColors.activeBg,
      badgeColor: SaColors.activeText,
      icon: Icons.sensors_rounded,
      isRead: false,
    ),
    SaNotificationItem(
      id: 'notif_2',
      category: NotificationCategory.leaveRequest,
      title: 'Đơn xin nghỉ học đã được duyệt',
      message:
          'TS. Lê Quang Hưng đã duyệt đơn xin nghỉ học môn Cơ học Đất & Nền móng (XD105).',
      timeAgo: '25 phút trước',
      scheduleContext: SaClassScheduleConfig.formatPeriodRange(7, 9),
      badgeText: 'Đơn từ',
      badgeBg: SaColors.successBg,
      badgeColor: SaColors.successText,
      icon: Icons.check_circle_outline_rounded,
      isRead: false,
    ),
    SaNotificationItem(
      id: 'notif_3',
      category: NotificationCategory.leaveRequest,
      title: 'Đơn xin tới muộn đang chờ giảng viên xác nhận',
      message:
          'Giờ dự kiến đến lớp: 06:50 • Lý do: Xe buýt tuyến 03 ùn tắc khu vực Giải Phóng.',
      timeAgo: '2 giờ trước',
      scheduleContext: SaClassScheduleConfig.formatPeriodRange(1, 3),
      badgeText: 'Chờ duyệt',
      badgeBg: SaColors.warningBg,
      badgeColor: SaColors.warningText,
      icon: Icons.schedule_send_outlined,
      isRead: false,
    ),
    SaNotificationItem(
      id: 'notif_4',
      category: NotificationCategory.scheduleSync,
      title: 'Đồng bộ lịch học & khung giờ Tiết 1–15 thành công',
      message:
          'Dữ liệu thời khóa biểu từ hệ thống HUCE đã được cập nhật theo chuẩn 15 tiết (06:30 – 20:55).',
      timeAgo: 'Hôm nay, 06:15',
      badgeText: 'HUCE Sync',
      badgeBg: SaColors.primarySoft,
      badgeColor: SaColors.primary,
      icon: Icons.sync_rounded,
      isRead: true,
    ),
  ];

  int get _unreadCount => _items.where((item) => !item.isRead).length;

  List<SaNotificationItem> get _filteredItems {
    return _items.where((item) {
      final matchesCategory = _selectedCategory == NotificationCategory.all ||
          item.category == _selectedCategory;
      final matchesUnread = !_onlyUnread || !item.isRead;
      return matchesCategory && matchesUnread;
    }).toList();
  }

  void _markAllAsRead() {
    setState(() {
      for (final item in _items) {
        item.isRead = true;
      }
    });
  }

  void _handleItemTap(SaNotificationItem item) {
    setState(() => item.isRead = true);

    if (item.category == NotificationCategory.attendance &&
        widget.onOpenAttendance != null) {
      widget.onOpenAttendance!.call();
      return;
    }
    if (item.category == NotificationCategory.leaveRequest &&
        widget.onOpenLeaveRequest != null) {
      widget.onOpenLeaveRequest!.call();
      return;
    }
    if (item.category == NotificationCategory.scheduleSync &&
        widget.onOpenSchedule != null) {
      widget.onOpenSchedule!.call();
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: SaColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: item.badgeBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.badgeText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: item.badgeColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    item.timeAgo,
                    style: const TextStyle(
                      fontSize: 12,
                      color: SaColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: SaColors.textPrimary,
                ),
              ),
              if (item.scheduleContext != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Khung giờ: ${item.scheduleContext}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: SaColors.primary,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                item.message,
                style: const TextStyle(
                  fontSize: 14,
                  color: SaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Đóng'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filteredItems;

    return Scaffold(
      backgroundColor: SaColors.border,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            color: SaColors.background,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildFilterBar(),
                        const SizedBox(height: 14),
                        if (visibleItems.isEmpty)
                          _buildEmptyCard()
                        else
                          for (int i = 0; i < visibleItems.length; i++) ...[
                            if (i > 0) const SizedBox(height: 10),
                            _NotificationCard(
                              item: visibleItems[i],
                              onTap: () => _handleItemTap(visibleItems[i]),
                            ),
                          ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 44, 16, 22),
      decoration: const BoxDecoration(
        color: SaColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.maybePop(context),
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Thông báo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_unreadCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: SaColors.surface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$_unreadCount mới',
                          style: const TextStyle(
                            color: SaColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                const Text(
                  'Cập nhật điểm danh, đơn từ & lịch học',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              ),
              child: const Text(
                'Đọc tất cả',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    final categories = [
      (NotificationCategory.all, 'Tất cả'),
      (NotificationCategory.attendance, 'Điểm danh'),
      (NotificationCategory.leaveRequest, 'Đơn từ'),
      (NotificationCategory.scheduleSync, 'Lịch & HUCE'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((entry) {
              final active = _selectedCategory == entry.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(entry.$2),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedCategory = entry.$1),
                  selectedColor: SaColors.primarySoft,
                  backgroundColor: SaColors.surface,
                  side: BorderSide(
                    color: active ? SaColors.primary : SaColors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? SaColors.primary : SaColors.textSecondary,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            FilterChip(
              label: const Text('Chỉ tin chưa đọc'),
              selected: _onlyUnread,
              onSelected: (val) => setState(() => _onlyUnread = val),
              selectedColor: SaColors.primarySoft,
              backgroundColor: SaColors.surface,
              side: BorderSide(
                color: _onlyUnread ? SaColors.primary : SaColors.border,
              ),
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _onlyUnread ? SaColors.primary : SaColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SaColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 36,
            color: SaColors.textSecondary,
          ),
          SizedBox(height: 10),
          Text(
            'Không có thông báo phù hợp',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: SaColors.textPrimary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Thử chuyển sang bộ lọc khác hoặc tắt chế độ chỉ tin chưa đọc.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: SaColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final SaNotificationItem item;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final unread = !item.isRead;

    return Material(
      color: unread ? SaColors.primarySoft.withValues(alpha: 0.35) : SaColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: unread
                  ? SaColors.primary.withValues(alpha: 0.3)
                  : SaColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, size: 20, color: item.badgeColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: item.badgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.badgeText,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: item.badgeColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.timeAgo,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: SaColors.textSecondary,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: SaColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                        color: SaColors.textPrimary,
                      ),
                    ),
                    if (item.scheduleContext != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.scheduleContext!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: SaColors.primary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: SaColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}