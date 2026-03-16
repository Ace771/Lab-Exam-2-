import '../../domain/entities/leave_request.dart';
import '../../domain/repositories/leave_repository.dart';
import '../datasources/leave_local_datasource.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  final LeaveLocalDataSource localDataSource;

  LeaveRepositoryImpl(this.localDataSource);

  @override
  Future<void> createLeaveRequest(LeaveRequest leaveRequest) {
    return localDataSource.createLeaveRequest(leaveRequest);
  }

  @override
  Future<List<LeaveRequest>> getLeaveRequests({
    required String employeeName,
  }) {
    return localDataSource.getLeaveRequests(employeeName: employeeName);
  }
}