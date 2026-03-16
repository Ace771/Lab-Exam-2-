import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/leave_request.dart';
import '../widgets/leave_status_chip.dart';

class LeaveDetailPage extends StatelessWidget {
  final LeaveRequest leave;

  const LeaveDetailPage({
    super.key,
    required this.leave,
  });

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

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  int _totalDays() {
    return leave.endDate.difference(leave.startDate).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
    final heroTag = 'leave-card-${leave.id}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('รายละเอียดคำขอลา'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Hero(
            tag: heroTag,
            child: Material(
              color: Colors.transparent,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 54,
                            height: 54,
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _leaveTypeLabel(leave.leaveType),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  leave.employeeName,
                                  style: const TextStyle(
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          LeaveStatusChip(status: leave.status),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 12),
                      _InfoRow(
                        label: 'วันที่เริ่มลา',
                        value: _formatDate(leave.startDate),
                      ),
                      _InfoRow(
                        label: 'วันที่สิ้นสุดลา',
                        value: _formatDate(leave.endDate),
                      ),
                      _InfoRow(
                        label: 'จำนวนวัน',
                        value: '${_totalDays()} วัน',
                      ),
                      _InfoRow(
                        label: 'สร้างเมื่อ',
                        value: DateFormat('dd/MM/yyyy HH:mm')
                            .format(leave.createdAt),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'เหตุผลการลา',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Text(
                          leave.reason,
                          style: const TextStyle(
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}