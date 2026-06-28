import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'history_database.g.dart';

class HistoryRecords extends Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get mode => text()();
  TextColumn get useCaseId => text()();
  TextColumn get useCaseName => text()();
  TextColumn get primaryImagePath => text()();
  RealColumn get imageWidth => real()();
  RealColumn get imageHeight => real()();
  TextColumn get detectionsJson => text()();
  TextColumn get liveFramesJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [HistoryRecords])
class HistoryDatabase extends _$HistoryDatabase {
  HistoryDatabase() : super(_openConnection());

  HistoryDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'history_db');
  }
}
