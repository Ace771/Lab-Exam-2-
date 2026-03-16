import 'package:flutter_test/flutter_test.dart';
import 'package:hris_smart_assistant/features/leave/domain/entities/leave_request.dart';
import 'package:hris_smart_assistant/features/leave/domain/repositories/leave_repository.dart';
import 'package:hris_smart_assistant/features/leave/domain/usecases/create_leave_request.dart';
import 'package:hris_smart_assistant/features/leave/domain/usecases/get_leave_requests.dart';
import 'package:hris_smart_assistant/features/leave/presentation/providers/leave_providers.dart';

class FakeLeaveRepository implements LeaveRepository {
  final List<LeaveRequest> storage;

  FakeLeaveRepository(this.storage);

  @override
  Future<void> createLeaveRequest(LeaveRequest leaveRequest) async {
    storage.insert(0, leaveRequest);
  }

  @override
  Future<List<LeaveRequest>> getLeaveRequests({
    required String employeeName,
  }) async {
    return storage.where((e) => e.employeeName == employeeName).toList();
  }
}

void main() {
  group('LeaveController', () {
    late FakeLeaveRepository repository;
    late LeaveController controller;

    const employeeName = 'Sek Chat';

    setUp(() {
      repository = FakeLeaveRepository([
        LeaveRequest(
          id: 'L001',
          employeeName: employeeName,
          leaveType: LeaveType.sick,
          startDate: DateTime(2026, 3, 10),
          endDate: DateTime(2026, 3, 10),
          reason: 'ป่วยและต้องการพักรักษาตัว',
          status: LeaveStatus.pending,
          createdAt: DateTime(2026, 3, 9),
        ),
      ]);

      controller = LeaveController(
        getLeaveRequestsUseCase: GetLeaveRequestsUseCase(repository),
        createLeaveRequestUseCase: CreateLeaveRequestUseCase(repository),
        employeeName: employeeName,
      );
    });

    test('initial state should eventually load leave requests', () async {
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(controller.state.leaveRequests.length, 1);
      expect(controller.state.leaveRequests.first.employeeName, employeeName);
      expect(controller.state.errorMessage, isNull);
    });

    test('createLeaveRequest should add new leave request', () async {
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final newLeave = LeaveRequest(
        id: 'L002',
        employeeName: employeeName,
        leaveType: LeaveType.personal,
        startDate: DateTime(2026, 3, 20),
        endDate: DateTime(2026, 3, 20),
        reason: 'มีธุระส่วนตัวสำคัญ',
        status: LeaveStatus.pending,
        createdAt: DateTime(2026, 3, 16),
      );

      await controller.createLeaveRequest(newLeave);

      expect(controller.state.leaveRequests.length, 2);
      expect(controller.state.leaveRequests.first.id, 'L002');
      expect(controller.state.errorMessage, isNull);
    });

    test('loadLeaveRequests should keep state error null on success', () async {
      await controller.loadLeaveRequests();

      expect(controller.state.isLoading, false);
      expect(controller.state.errorMessage, isNull);
      expect(controller.state.leaveRequests.isNotEmpty, true);
    });
  });
}