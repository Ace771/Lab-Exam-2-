import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class LeaveRequestsTable extends Table {
  TextColumn get id => text()();
  TextColumn get employeeName => text()();
  TextColumn get leaveType => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  TextColumn get reason => text()();
  TextColumn get status => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [LeaveRequestsTable],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<List<LeaveRequestsTableData>> getLeaveRequestsByEmployee(
    String employeeName,
  ) {
    return (select(leaveRequestsTable)
          ..where((tbl) => tbl.employeeName.equals(employeeName))
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.createdAt),
          ]))
        .get();
  }

  Future<void> insertLeaveRequest(LeaveRequestsTableCompanion data) async {
    await into(leaveRequestsTable).insert(
      data,
      mode: InsertMode.insertOrReplace,
    );
  }

  Future<int> countLeaveRequests() async {
    final query = selectOnly(leaveRequestsTable)
      ..addColumns([leaveRequestsTable.id.count()]);
    final row = await query.getSingle();
    return row.read(leaveRequestsTable.id.count()) ?? 0;
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'hris_smart_assistant.sqlite'));
    return NativeDatabase(file);
  });
}