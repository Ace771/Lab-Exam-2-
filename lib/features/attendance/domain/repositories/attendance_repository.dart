import '../entities/attendance_record.dart';

abstract class AttendanceRepository {
  Future<List<AttendanceRecord>> getAttendanceRecords({
    required String employeeName,
  });

  Future<void> checkIn({
    required String employeeName,
    required AttendanceLocationType locationType,
    required String note,
  });

  Future<void> checkOut({
    required String employeeName,
  });
}