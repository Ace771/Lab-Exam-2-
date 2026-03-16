import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/leave_request.dart';
import '../providers/leave_providers.dart';
import '../widgets/leave_status_chip.dart';
import 'leave_detail_page.dart';
import 'leave_form_page.dart';

@RoutePage()
class LeaveListPage extends ConsumerStatefulWidget {
  final AppUser currentUser;

  const LeaveListPage({
    super.key,
    required this.currentUser,
  });

  @override
  ConsumerState<LeaveListPage> createState() => _LeaveListPageState();
}

class _LeaveListPageState extends ConsumerState<LeaveListPage> {
  bool _compactMode = false;

  String _leaveTypeLabel(LeaveType type) {
    switch (type) {
      case LeaveType.sick:
        return 'ลาป่วย';
      case LeaveType.personal:
        return 'ลากิจ';
      case LeaveType.vacation:
        return 'ลาพักร้อน';
      case LeaveType.workFromSite:
        return 'Work From Site';
    }
  }

  String _formatDateRange(DateTime start, DateTime end) {
    final formatter = DateFormat('dd/MM/yyyy');
    return '${formatter.format(start)} - ${formatter.format(end)}';
  }

  int _totalDays(LeaveRequest leave) {
    return leave.endDate.difference(leave.startDate).inDays + 1;
  }

  Future<void> _openCreateLeaveForm() async {
    final result = await Navigator.of(context).push<LeaveRequest>(
      MaterialPageRoute(
        builder: (_) => LeaveFormPage(
          employeeName: widget.currentUser.fullName,
        ),
      ),
    );

    if (result != null) {
      await ref
          .read(leaveControllerProvider(widget.currentUser.fullName).notifier)
          .createLeaveRequest(result);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกคำขอลาเรียบร้อย'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final leaveState = ref.watch(
      leaveControllerProvider(widget.currentUser.fullName),
    );

    final leaveRequests = leaveState.leaveRequests;
    final pendingCount =
        leaveRequests.where((e) => e.status == LeaveStatus.pending).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Requests'),
        actions: [
          IconButton(
            tooltip: 'สลับขนาดการ์ด',
            onPressed: () {
              setState(() {
                _compactMode = !_compactMode;
              });
            },
            icon: Icon(
              _compactMode
                  ? Icons.view_agenda_outlined
                  : Icons.view_compact_alt_outlined,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateLeaveForm,
        icon: const Icon(Icons.add),
        label: const Text('สร้างคำขอลา'),
      ),
      body: leaveState.isLoading && leaveRequests.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.all(_compactMode ? 16 : 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF4F46E5),
                        Color(0xFF6366F1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(_compactMode ? 18 : 26),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x224F46E5),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.event_note_outlined,
                        color: Colors.white,
                        size: _compactMode ? 34 : 42,
                      ),
                      SizedBox(height: _compactMode ? 10 : 14),
                      Text(
                        'ระบบจัดการคำขอลา',
                        style: TextStyle(
                          fontSize: _compactMode ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'สร้าง ตรวจสอบ และดูรายละเอียดคำขอลาได้จากหน้าจอนี้',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _StatBadge(
                            label: 'ทั้งหมด',
                            value: '${leaveRequests.length}',
                          ),
                          const SizedBox(width: 10),
                          _StatBadge(
                            label: 'Pending',
                            value: '$pendingCount',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (leaveState.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        leaveState.errorMessage!,
                        style: const TextStyle(color: Color(0xFFB42318)),
                      ),
                    ),
                  ),
                if (leaveRequests.isEmpty)
                  const _EmptyLeaveView()
                else
                  ...leaveRequests.map((leave) {
                    final heroTag = 'leave-card-${leave.id}';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Hero(
                        tag: heroTag,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      LeaveDetailPage(leave: leave),
                                ),
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.all(_compactMode ? 14 : 18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(
                                  _compactMode ? 18 : 22,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x12000000),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: _compactMode ? 44 : 52,
                                    height: _compactMode ? 44 : 52,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEEF2FF),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(
                                      Icons.event_note_outlined,
                                      color: Colors.indigo,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _leaveTypeLabel(leave.leaveType),
                                          style: TextStyle(
                                            fontSize: _compactMode ? 16 : 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          _formatDateRange(
                                            leave.startDate,
                                            leave.endDate,
                                          ),
                                          style: const TextStyle(
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${_totalDays(leave)} วัน',
                                          style: const TextStyle(
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          leave.reason,
                                          maxLines: _compactMode ? 1 : 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      LeaveStatusChip(status: leave.status),
                                      const SizedBox(height: 14),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: Colors.black38,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;

  const _StatBadge({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyLeaveView extends StatelessWidget {
  const _EmptyLeaveView();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: Colors.indigo,
          ),
          SizedBox(height: 14),
          Text(
            'ยังไม่มีคำขอลา',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'กดปุ่ม "สร้างคำขอลา" เพื่อเพิ่มข้อมูลใหม่',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}