import '../entities/attendance_record.dart';
import '../repositories/attendance_repository.dart';

class CheckInUseCase {
  final AttendanceRepository repository;

  CheckInUseCase(this.repository);

  Future<void> call({
    required String employeeName,
    required AttendanceLocationType locationType,
    required String note,
  }) {
    return repository.checkIn(
      employeeName: employeeName,
      locationType: locationType,
      note: note,
    );
  }
}