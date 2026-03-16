enum AttendanceLocationType {
  office,
  remote,
  clientSite,
}

class AttendanceRecord {
  final String id;
  final String employeeName;
  final DateTime date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final AttendanceLocationType locationType;
  final String note;

  const AttendanceRecord({
    required this.id,
    required this.employeeName,
    required this.date,
    required this.checkInTime,
    required this.checkOutTime,
    required this.locationType,
    required this.note,
  });

  AttendanceRecord copyWith({
    String? id,
    String? employeeName,
    DateTime? date,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    AttendanceLocationType? locationType,
    String? note,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      employeeName: employeeName ?? this.employeeName,
      date: date ?? this.date,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      locationType: locationType ?? this.locationType,
      note: note ?? this.note,
    );
  }
}