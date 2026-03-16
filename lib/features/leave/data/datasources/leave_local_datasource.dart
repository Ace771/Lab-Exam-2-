import '../../../../core/database/app_database.dart';
import '../../domain/entities/leave_request.dart';

class LeaveLocalDataSource {
  final AppDatabase database;

  LeaveLocalDataSource(this.database);

  Future<void> seedData({
    required String employeeName,
  }) async {
    final count = await database.countLeaveRequests();
    if (count > 0) return;

    final now = DateTime.now();

    final seedItems = [
      LeaveRequest(
        id: 'L001',
        employeeName: employeeName,
        leaveType: LeaveType.sick,
        startDate: now.subtract(const Duration(days: 2)),
        endDate: now.subtract(const Duration(days: 2)),
        reason: 'มีอาการไข้และปวดศีรษะ จึงขอหยุดพักรักษาตัว 1 วัน',
        status: LeaveStatus.approved,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      LeaveRequest(
        id: 'L002',
        employeeName: employeeName,
        leaveType: LeaveType.personal,
        startDate: now.add(const Duration(days: 3)),
        endDate: now.add(const Duration(days: 3)),
        reason: 'มีธุระสำคัญเกี่ยวกับเอกสารทางราชการ จึงขอลากิจ 1 วัน',
        status: LeaveStatus.pending,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    for (final item in seedItems) {
      await createLeaveRequest(item);
    }
  }

  Future<List<LeaveRequest>> getLeaveRequests({
    required String employeeName,
  }) async {
    await seedData(employeeName: employeeName);

    final rows = await database.getLeaveRequestsByEmployee(employeeName);

    return rows.map(_mapRowToEntity).toList();
  }

  Future<void> createLeaveRequest(LeaveRequest leaveRequest) async {
    await database.insertLeaveRequest(
      LeaveRequestsTableCompanion.insert(
        id: leaveRequest.id,
        employeeName: leaveRequest.employeeName,
        leaveType: leaveRequest.leaveType.name,
        startDate: leaveRequest.startDate,
        endDate: leaveRequest.endDate,
        reason: leaveRequest.reason,
        status: leaveRequest.status.name,
        createdAt: leaveRequest.createdAt,
      ),
    );
  }

  LeaveRequest _mapRowToEntity(LeaveRequestsTableData row) {
    return LeaveRequest(
      id: row.id,
      employeeName: row.employeeName,
      leaveType: LeaveType.values.firstWhere(
        (e) => e.name == row.leaveType,
        orElse: () => LeaveType.sick,
      ),
      startDate: row.startDate,
      endDate: row.endDate,
      reason: row.reason,
      status: LeaveStatus.values.firstWhere(
        (e) => e.name == row.status,
        orElse: () => LeaveStatus.pending,
      ),
      createdAt: row.createdAt,
    );
  }
}