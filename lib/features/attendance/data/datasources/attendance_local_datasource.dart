import 'package:uuid/uuid.dart';

import '../../domain/entities/attendance_record.dart';

class AttendanceLocalDataSource {
  final List<AttendanceRecord> _storage = [];

  List<AttendanceRecord> seedData({
    required String employeeName,
  }) {
    if (_storage.isNotEmpty) {
      return List<AttendanceRecord>.from(_storage);
    }

    final now = DateTime.now();

    _storage.addAll([
      AttendanceRecord(
        id: 'A001',
        employeeName: employeeName,
        date: DateTime(now.year, now.month, now.day - 2),
        checkInTime: DateTime(now.year, now.month, now.day - 2, 9, 0),
        checkOutTime: DateTime(now.year, now.month, now.day - 2, 17, 10),
        locationType: AttendanceLocationType.office,
        note: 'ทำงานตามปกติที่สำนักงาน',
      ),
      AttendanceRecord(
        id: 'A002',
        employeeName: employeeName,
        date: DateTime(now.year, now.month, now.day - 1),
        checkInTime: DateTime(now.year, now.month, now.day - 1, 8, 45),
        checkOutTime: DateTime(now.year, now.month, now.day - 1, 17, 5),
        locationType: AttendanceLocationType.remote,
        note: 'Remote support และทดสอบระบบ',
      ),
    ]);

    return List<AttendanceRecord>.from(_storage);
  }

  Future<List<AttendanceRecord>> getAttendanceRecords({
    required String employeeName,
  }) async {
    if (_storage.isEmpty) {
      seedData(employeeName: employeeName);
    }

    return List<AttendanceRecord>.from(_storage);
  }

  Future<void> checkIn({
    required String employeeName,
    required AttendanceLocationType locationType,
    required String note,
  }) async {
    final now = DateTime.now();

    final todayRecord = _findTodayRecord();

    if (todayRecord != null && todayRecord.checkInTime != null) {
      throw Exception('วันนี้เช็กอินแล้ว');
    }

    final record = AttendanceRecord(
      id: const Uuid().v4(),
      employeeName: employeeName,
      date: DateTime(now.year, now.month, now.day),
      checkInTime: now,
      checkOutTime: null,
      locationType: locationType,
      note: note.trim().isEmpty ? 'ไม่มีหมายเหตุ' : note.trim(),
    );

    _storage.insert(0, record);
  }

  Future<void> checkOut({
    required String employeeName,
  }) async {
    final now = DateTime.now();
    final todayRecord = _findTodayRecord();

    if (todayRecord == null || todayRecord.checkInTime == null) {
      throw Exception('กรุณาเช็กอินก่อน');
    }

    if (todayRecord.checkOutTime != null) {
      throw Exception('วันนี้เช็กเอาต์แล้ว');
    }

    final updated = todayRecord.copyWith(checkOutTime: now);

    final index = _storage.indexWhere((record) => record.id == todayRecord.id);
    if (index != -1) {
      _storage[index] = updated;
    }
  }

  AttendanceRecord? _findTodayRecord() {
    final now = DateTime.now();

    try {
      return _storage.firstWhere(
        (record) =>
            record.date.year == now.year &&
            record.date.month == now.month &&
            record.date.day == now.day,
      );
    } catch (_) {
      return null;
    }
  }
}