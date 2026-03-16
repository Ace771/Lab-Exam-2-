import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/datasources/leave_local_datasource.dart';
import '../../data/repositories/leave_repository_impl.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/repositories/leave_repository.dart';
import '../../domain/usecases/create_leave_request.dart';
import '../../domain/usecases/get_leave_requests.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

final leaveLocalDataSourceProvider = Provider<LeaveLocalDataSource>((ref) {
  final database = ref.read(appDatabaseProvider);
  return LeaveLocalDataSource(database);
});

final leaveRepositoryProvider = Provider<LeaveRepository>((ref) {
  final localDataSource = ref.read(leaveLocalDataSourceProvider);
  return LeaveRepositoryImpl(localDataSource);
});

final getLeaveRequestsUseCaseProvider = Provider<GetLeaveRequestsUseCase>((ref) {
  final repository = ref.read(leaveRepositoryProvider);
  return GetLeaveRequestsUseCase(repository);
});

final createLeaveRequestUseCaseProvider =
    Provider<CreateLeaveRequestUseCase>((ref) {
  final repository = ref.read(leaveRepositoryProvider);
  return CreateLeaveRequestUseCase(repository);
});

class LeaveState {
  final bool isLoading;
  final List<LeaveRequest> leaveRequests;
  final String? errorMessage;

  const LeaveState({
    required this.isLoading,
    required this.leaveRequests,
    this.errorMessage,
  });

  factory LeaveState.initial() {
    return const LeaveState(
      isLoading: false,
      leaveRequests: [],
      errorMessage: null,
    );
  }

  LeaveState copyWith({
    bool? isLoading,
    List<LeaveRequest>? leaveRequests,
    String? errorMessage,
  }) {
    return LeaveState(
      isLoading: isLoading ?? this.isLoading,
      leaveRequests: leaveRequests ?? this.leaveRequests,
      errorMessage: errorMessage,
    );
  }
}

class LeaveController extends StateNotifier<LeaveState> {
  final GetLeaveRequestsUseCase getLeaveRequestsUseCase;
  final CreateLeaveRequestUseCase createLeaveRequestUseCase;
  final String employeeName;

  LeaveController({
    required this.getLeaveRequestsUseCase,
    required this.createLeaveRequestUseCase,
    required this.employeeName,
  }) : super(LeaveState.initial()) {
    loadLeaveRequests();
  }

  Future<void> loadLeaveRequests() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final leaveRequests = await getLeaveRequestsUseCase(
        employeeName: employeeName,
      );

      state = state.copyWith(
        isLoading: false,
        leaveRequests: leaveRequests,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'โหลดข้อมูลคำขอลาไม่สำเร็จ',
      );
    }
  }

  Future<void> createLeaveRequest(LeaveRequest leaveRequest) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await createLeaveRequestUseCase(leaveRequest);
      final updatedList = await getLeaveRequestsUseCase(
        employeeName: employeeName,
      );

      state = state.copyWith(
        isLoading: false,
        leaveRequests: updatedList,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'บันทึกคำขอลาไม่สำเร็จ',
      );
    }
  }
}

final leaveControllerProvider = StateNotifierProvider.family<
    LeaveController, LeaveState, String>((ref, employeeName) {
  final getLeaveRequestsUseCase = ref.read(getLeaveRequestsUseCaseProvider);
  final createLeaveRequestUseCase = ref.read(createLeaveRequestUseCaseProvider);

  return LeaveController(
    getLeaveRequestsUseCase: getLeaveRequestsUseCase,
    createLeaveRequestUseCase: createLeaveRequestUseCase,
    employeeName: employeeName,
  );
});