import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/attendance_local_datasource.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/usecases/check_in.dart';
import '../../domain/usecases/check_out.dart';
import '../../domain/usecases/get_attendance_records.dart';

final attendanceLocalDataSourceProvider =
    Provider<AttendanceLocalDataSource>((ref) {
  return AttendanceLocalDataSource();
});

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  final localDataSource = ref.read(attendanceLocalDataSourceProvider);
  return AttendanceRepositoryImpl(localDataSource);
});

final getAttendanceRecordsUseCaseProvider =
    Provider<GetAttendanceRecordsUseCase>((ref) {
  final repository = ref.read(attendanceRepositoryProvider);
  return GetAttendanceRecordsUseCase(repository);
});

final checkInUseCaseProvider = Provider<CheckInUseCase>((ref) {
  final repository = ref.read(attendanceRepositoryProvider);
  return CheckInUseCase(repository);
});

final checkOutUseCaseProvider = Provider<CheckOutUseCase>((ref) {
  final repository = ref.read(attendanceRepositoryProvider);
  return CheckOutUseCase(repository);
});

class AttendanceState {
  final bool isLoading;
  final List<AttendanceRecord> records;
  final String? errorMessage;

  const AttendanceState({
    required this.isLoading,
    required this.records,
    this.errorMessage,
  });

  factory AttendanceState.initial() {
    return const AttendanceState(
      isLoading: false,
      records: [],
      errorMessage: null,
    );
  }

  AttendanceState copyWith({
    bool? isLoading,
    List<AttendanceRecord>? records,
    String? errorMessage,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      records: records ?? this.records,
      errorMessage: errorMessage,
    );
  }
}

class AttendanceController extends StateNotifier<AttendanceState> {
  final GetAttendanceRecordsUseCase getAttendanceRecordsUseCase;
  final CheckInUseCase checkInUseCase;
  final CheckOutUseCase checkOutUseCase;
  final String employeeName;

  AttendanceController({
    required this.getAttendanceRecordsUseCase,
    required this.checkInUseCase,
    required this.checkOutUseCase,
    required this.employeeName,
  }) : super(AttendanceState.initial()) {
    loadAttendanceRecords();
  }

  Future<void> loadAttendanceRecords() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final records = await getAttendanceRecordsUseCase(
        employeeName: employeeName,
      );

      state = state.copyWith(
        isLoading: false,
        records: records,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'โหลดข้อมูลการลงเวลาไม่สำเร็จ',
      );
    }
  }

  Future<void> checkIn({
    required AttendanceLocationType locationType,
    required String note,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await checkInUseCase(
        employeeName: employeeName,
        locationType: locationType,
        note: note,
      );

      final updatedRecords = await getAttendanceRecordsUseCase(
        employeeName: employeeName,
      );

      state = state.copyWith(
        isLoading: false,
        records: updatedRecords,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> checkOut() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await checkOutUseCase(employeeName: employeeName);

      final updatedRecords = await getAttendanceRecordsUseCase(
        employeeName: employeeName,
      );

      state = state.copyWith(
        isLoading: false,
        records: updatedRecords,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}

final attendanceControllerProvider = StateNotifierProvider.family<
    AttendanceController, AttendanceState, String>((ref, employeeName) {
  final getAttendanceRecordsUseCase =
      ref.read(getAttendanceRecordsUseCaseProvider);
  final checkInUseCase = ref.read(checkInUseCaseProvider);
  final checkOutUseCase = ref.read(checkOutUseCaseProvider);

  return AttendanceController(
    getAttendanceRecordsUseCase: getAttendanceRecordsUseCase,
    checkInUseCase: checkInUseCase,
    checkOutUseCase: checkOutUseCase,
    employeeName: employeeName,
  );
});