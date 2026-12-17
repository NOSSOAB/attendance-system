import 'package:flutter/material.dart';
import 'sa_periods.dart';
import 'student_controller.dart';
import '../portal_scope.dart';
import 'sa_theme.dart';
import '../../shared/models/student_home_model.dart';

class LeaveClassOption {
  final String id;
  final String courseCode;
  final String courseName;
  final String classGroup;
  final int startPeriod;
  final String date, slot;
  factory LeaveClassOption.fromSchedule(StudentScheduleItemModel item) {
    return LeaveClassOption(
      id: '${item.id}',
      courseCode: item.courseCode,
      courseName: item.courseName,
      classGroup: item.classSectionCode ?? '—',
      room: item.room,
      lecturer: item.lecturerName,
      date: item.dayLabel,
      slot: '${item.startTime} - ${item.endTime}',
      startPeriod:
          SaClassScheduleConfig.periods
              .where((p) => p.startText == item.startTime)
              .firstOrNull
              ?.period ??
          1,
      endPeriod:
          SaClassScheduleConfig.periods
              .where((p) => p.endText == item.endTime)
              .firstOrNull
              ?.period ??
          1,
    );
  }

  final int endPeriod;
  final String room;
  final String lecturer;

  const LeaveClassOption({
    required this.date,
    required this.slot,
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.classGroup,
    required this.startPeriod,
    required this.endPeriod,
    required this.room,
    required this.lecturer,
  });

  String get timeRangeText => '$date • $slot';
}

class SubmittedLeaveRequest {
  final String id;
  final String typeLabel;
  final String courseCode;
  final String courseName;
  final String timeInfo;
  final String? expectedArrival;
  final String reason;
  final String? attachmentName;
  final String statusText;
  final Color statusBg;
  final Color statusColor;

  const SubmittedLeaveRequest({
    required this.id,
    required this.typeLabel,
    required this.courseCode,
    required this.courseName,
    required this.timeInfo,
    this.expectedArrival,
    required this.reason,
    this.attachmentName,
    required this.statusText,
    required this.statusBg,
    required this.statusColor,
  });
}

class StudentLeaveRequestScreen extends StatefulWidget {
  final LeaveClassOption? initialClass;
  final String? initialRequestType;

  const StudentLeaveRequestScreen({
    super.key,
    this.initialClass,
    this.initialRequestType,
  });

  @override
  State<StudentLeaveRequestScreen> createState() =>
      _StudentLeaveRequestScreenState();
}

class _StudentLeaveRequestScreenState extends State<StudentLeaveRequestScreen> {
  StudentController get store => studentOf(context, watch: false);
  late final List<LeaveClassOption> _classOptions;
  bool sending = false;
  late LeaveClassOption _selectedClass;
  late bool _isLateArrival;
  late String _selectedArrivalTime;
  String? _attachmentName;
  String? _formError;

  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _customArrivalController =
      TextEditingController();

  List<SubmittedLeaveRequest> get _history => [
    for (final r in store.requests)
      SubmittedLeaveRequest(
        id: '${r['id']}',
        typeLabel: r['kind'] == 'late' ? 'Xin tới muộn' : 'Xin nghỉ học',
        courseCode: r['courseCode'],
        courseName: r['courseName'],
        timeInfo: r['date'],
        expectedArrival: r['arrival'],
        reason: r['reason'],
        attachmentName: null,
        statusText: r['label'],
        statusBg: r['status'] == 'approved'
            ? SaColors.successBg
            : r['status'] == 'pending'
            ? SaColors.warningBg
            : SaColors.dangerBg,
        statusColor: r['status'] == 'approved'
            ? SaColors.successText
            : r['status'] == 'pending'
            ? SaColors.warningText
            : SaColors.dangerText,
      ),
  ];

  @override
  void initState() {
    super.initState();
    final initial = widget.initialClass;
    _classOptions = [
      ?initial,
      for (final item in {...store.today, ...store.upcoming})
        if (initial?.id != item.id.toString() || initial?.date != item.dayLabel)
          LeaveClassOption.fromSchedule(item),
    ];
    if (_classOptions.isEmpty) return;
    _selectedClass = _classOptions.first;
    _isLateArrival = widget.initialRequestType == 'Xin tới muộn';
    _selectedArrivalTime = _suggestedArrivalTimes(_selectedClass).first;
    _customArrivalController.text = _selectedArrivalTime;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _customArrivalController.dispose();
    super.dispose();
  }

  List<String> _suggestedArrivalTimes(LeaveClassOption cls) {
    final startPeriod = SaClassScheduleConfig.ofPeriod(cls.startPeriod);
    final midPeriod = SaClassScheduleConfig.ofPeriod(
      cls.endPeriod > cls.startPeriod ? cls.startPeriod + 1 : cls.startPeriod,
    );
    return [startPeriod.startText, startPeriod.endText, midPeriod.startText];
  }

  void _onClassChanged(LeaveClassOption nextClass) {
    final suggestions = _suggestedArrivalTimes(nextClass);
    setState(() {
      _selectedClass = nextClass;
      _selectedArrivalTime = suggestions.first;
      _customArrivalController.text = _selectedArrivalTime;
      _formError = null;
    });
  }

  void _explainAttachmentAvailability() =>
      showMessage(context, 'Máy chủ chưa hỗ trợ tệp đính kèm.');
  Future<void> _submitRequest() async {
    if (sending) return;
    final reason = _reasonController.text.trim();
    final arrival = _customArrivalController.text.trim().isNotEmpty
        ? _customArrivalController.text.trim()
        : _selectedArrivalTime;

    if (reason.isEmpty) {
      setState(
        () => _formError = 'Vui lòng nhập lý do xin nghỉ hoặc tới muộn.',
      );
      return;
    }

    if (_isLateArrival && arrival.isEmpty) {
      setState(
        () => _formError = 'Vui lòng chọn hoặc nhập giờ dự kiến đến lớp.',
      );
      return;
    }

    setState(() {
      sending = true;
      _formError = null;
    });
    try {
      await store.submitLeave(
        int.parse(_selectedClass.id),
        _selectedClass.date,
        reason,
        _isLateArrival ? arrival : null,
      );
      if (!mounted) return;
      _reasonController.clear();
      showMessage(context, 'Đã gửi đơn tới giảng viên');
    } catch (e) {
      if (mounted) setState(() => _formError = displayError(e));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    studentOf(context);
    if (_classOptions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Xin phép')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Chưa có ca phù hợp. Chọn một buổi học trong lịch để gửi đơn.',
            ),
            for (final request in _history) _HistoryRequestCard(item: request),
          ],
        ),
      );
    }
    final arrivalSuggestions = _suggestedArrivalTimes(_selectedClass);

    return Scaffold(
      backgroundColor: SaColors.border,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            color: SaColors.background,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        Transform.translate(
                          offset: const Offset(0, -24),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildFormCard(arrivalSuggestions),
                                const SizedBox(height: 16),
                                _buildHistorySection(),
                              ],
                            ),
                          ),
                        ),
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
      padding: const EdgeInsets.fromLTRB(16, 44, 16, 44),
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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin nghỉ học / tới muộn',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Gửi đơn trực tiếp theo ngữ cảnh ca học',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(List<String> arrivalSuggestions) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '1. Chọn ca học / lớp học phần',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: SaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: SaColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SaColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<LeaveClassOption>(
                value: _selectedClass,
                isExpanded: true,
                borderRadius: BorderRadius.circular(14),
                items: _classOptions.map((cls) {
                  return DropdownMenuItem<LeaveClassOption>(
                    value: cls,
                    child: Text(
                      '${cls.date} • ${cls.courseCode} • ${cls.courseName}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: SaColors.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) _onClassChanged(value);
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SaColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _SummaryRow(
                  icon: Icons.schedule_rounded,
                  label: 'Khung giờ:',
                  value: _selectedClass.timeRangeText,
                ),
                const SizedBox(height: 6),
                _SummaryRow(
                  icon: Icons.location_on_outlined,
                  label: 'Phòng & Lớp:',
                  value:
                      '${_selectedClass.room} • ${_selectedClass.classGroup}',
                ),
                const SizedBox(height: 6),
                _SummaryRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Giảng viên:',
                  value: _selectedClass.lecturer,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '2. Loại đơn',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: SaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _TypeSelectorButton(
                  label: 'Xin nghỉ học',
                  icon: Icons.event_busy_outlined,
                  selected: !_isLateArrival,
                  onTap: () => setState(() {
                    _isLateArrival = false;
                    _formError = null;
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TypeSelectorButton(
                  label: 'Xin tới muộn',
                  icon: Icons.schedule_send_outlined,
                  selected: _isLateArrival,
                  onTap: () => setState(() {
                    _isLateArrival = true;
                    _formError = null;
                  }),
                ),
              ),
            ],
          ),
          if (_isLateArrival) ...[
            const SizedBox(height: 16),
            const Text(
              '3. Giờ dự kiến đến lớp',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: SaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: arrivalSuggestions.map((timeStr) {
                final active = _selectedArrivalTime == timeStr;
                return ChoiceChip(
                  label: Text(timeStr),
                  selected: active,
                  onSelected: (_) => setState(() {
                    _selectedArrivalTime = timeStr;
                    _customArrivalController.text = timeStr;
                  }),
                  selectedColor: SaColors.primarySoft,
                  backgroundColor: SaColors.background,
                  side: BorderSide(
                    color: active ? SaColors.primary : SaColors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? SaColors.primary : SaColors.textPrimary,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _customArrivalController,
              onChanged: (val) => _selectedArrivalTime = val,
              decoration: InputDecoration(
                labelText: 'Giờ dự kiến đến (HH:mm)',
                hintText: 'Ví dụ: 06:55 hoặc 13:10',
                prefixIcon: const Icon(Icons.access_time_rounded, size: 20),
                filled: true,
                fillColor: SaColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: SaColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: SaColors.border),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            _isLateArrival ? '4. Lý do tới muộn' : '3. Lý do xin nghỉ học',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: SaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            onChanged: (_) {
              if (_formError != null) setState(() => _formError = null);
            },
            decoration: InputDecoration(
              hintText: _isLateArrival
                  ? 'Nêu rõ lý do dự kiến đến trễ để giảng viên nắm thông tin...'
                  : 'Nêu rõ lý do xin nghỉ buổi học này...',
              filled: true,
              fillColor: SaColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: SaColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: SaColors.border),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Minh chứng đính kèm (tùy chọn)',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _explainAttachmentAvailability,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: SaColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _attachmentName != null
                      ? SaColors.primary.withValues(alpha: 0.45)
                      : SaColors.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _attachmentName != null
                        ? Icons.attach_file_rounded
                        : Icons.upload_file_outlined,
                    size: 20,
                    color: _attachmentName != null
                        ? SaColors.primary
                        : SaColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _attachmentName ?? 'Chọn tệp minh chứng (PDF, JPG, PNG)',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: _attachmentName != null
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: _attachmentName != null
                            ? SaColors.textPrimary
                            : SaColors.textSecondary,
                      ),
                    ),
                  ),
                  if (_attachmentName != null)
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => _attachmentName = null),
                    )
                  else
                    const Text(
                      'Đính kèm',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: SaColors.primary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_formError != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: SaColors.dangerBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _formError!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: SaColors.dangerText,
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: sending ? null : _submitRequest,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('Gửi đơn xét duyệt'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Đơn đã gửi gần đây',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: SaColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < _history.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _HistoryRequestCard(item: _history[i]),
        ],
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: SaColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: SaColors.textSecondary),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SaColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _TypeSelectorButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TypeSelectorButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? SaColors.primarySoft : SaColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? SaColors.primary : SaColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? SaColors.primary : SaColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? SaColors.primary : SaColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryRequestCard extends StatelessWidget {
  final SubmittedLeaveRequest item;

  const _HistoryRequestCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: SaColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${item.typeLabel} • ${item.courseCode}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: SaColors.primary,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: item.statusBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.statusText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: item.statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.courseName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: SaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.expectedArrival != null
                ? '${item.timeInfo} • Dự kiến đến: ${item.expectedArrival}'
                : item.timeInfo,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: SaColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.reason,
            style: const TextStyle(fontSize: 13, color: SaColors.textPrimary),
          ),
          if (item.attachmentName != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.attach_file_rounded,
                  size: 14,
                  color: SaColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.attachmentName!,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: SaColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
