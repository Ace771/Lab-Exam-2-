import '../entities/leave_request.dart';

abstract class LeaveRepository {
  Future<List<LeaveRequest>> getLeaveRequests({
    required String employeeName,
  });

  Future<void> createLeaveRequest(LeaveRequest leaveRequest);
}