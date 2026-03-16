import '../repositories/attendance_repository.dart';

class CheckOutUseCase {
  final AttendanceRepository repository;

  CheckOutUseCase(this.repository);

  Future<void> call({
    required String employeeName,
  }) {
    return repository.checkOut(employeeName: employeeName);
  }
}