import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';

class GetAttendanceRecordsUseCase {
  final AttendanceRepository repository;

  GetAttendanceRecordsUseCase(this.repository);

  Future<List<AttendanceRecord>> call({
    required String employeeName,
  }) {
    return repository.getAttendanceRecords(employeeName: employeeName);
  }
}