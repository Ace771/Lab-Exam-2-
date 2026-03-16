import '../../domain/entities/attendance_record.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_local_datasource.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceLocalDataSource localDataSource;

  AttendanceRepositoryImpl(this.localDataSource);

  @override
  Future<void> checkIn({
    required String employeeName,
    required AttendanceLocationType locationType,
    required String note,
  }) {
    return localDataSource.checkIn(
      employeeName: employeeName,
      locationType: locationType,
      note: note,
    );
  }

  @override
  Future<void> checkOut({
    required String employeeName,
  }) {
    return localDataSource.checkOut(employeeName: employeeName);
  }

  @override
  Future<List<AttendanceRecord>> getAttendanceRecords({
    required String employeeName,
  }) {
    return localDataSource.getAttendanceRecords(employeeName: employeeName);
  }
}