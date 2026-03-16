import '../entities/leave_request.dart';
import '../repositories/leave_repository.dart';

class CreateLeaveRequestUseCase {
  final LeaveRepository repository;

  CreateLeaveRequestUseCase(this.repository);

  Future<void> call(LeaveRequest leaveRequest) {
    return repository.createLeaveRequest(leaveRequest);
  }
}