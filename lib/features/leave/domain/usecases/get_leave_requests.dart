import '../entities/leave_request.dart';
import '../repositories/leave_repository.dart';

class GetLeaveRequestsUseCase {
  final LeaveRepository repository;

  GetLeaveRequestsUseCase(this.repository);

  Future<List<LeaveRequest>> call({
    required String employeeName,
  }) {
    return repository.getLeaveRequests(employeeName: employeeName);
  }
}