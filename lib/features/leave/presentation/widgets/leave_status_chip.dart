import 'package:flutter/material.dart';

import '../../domain/entities/leave_request.dart';

class LeaveStatusChip extends StatelessWidget {
  final LeaveStatus status;

  const LeaveStatusChip({
    super.key,
    required this.status,
  });

  Color _backgroundColor() {
    switch (status) {
      case LeaveStatus.pending:
        return const Color(0xFFFFF7ED);
      case LeaveStatus.approved:
        return const Color(0xFFECFDF3);
      case LeaveStatus.rejected:
        return const Color(0xFFFEF2F2);
    }
  }

  Color _textColor() {
    switch (status) {
      case LeaveStatus.pending:
        return const Color(0xFFC2410C);
      case LeaveStatus.approved:
        return const Color(0xFF027A48);
      case LeaveStatus.rejected:
        return const Color(0xFFB42318);
    }
  }

  String _label() {
    switch (status) {
      case LeaveStatus.pending:
        return 'Pending';
      case LeaveStatus.approved:
        return 'Approved';
      case LeaveStatus.rejected:
        return 'Rejected';
    }
  }

  IconData _icon() {
    switch (status) {
      case LeaveStatus.pending:
        return Icons.schedule_outlined;
      case LeaveStatus.approved:
        return Icons.check_circle_outline;
      case LeaveStatus.rejected:
        return Icons.cancel_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: _backgroundColor(),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _icon(),
            size: 14,
            color: _textColor(),
          ),
          const SizedBox(width: 6),
          Text(
            _label(),
            style: TextStyle(
              color: _textColor(),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}