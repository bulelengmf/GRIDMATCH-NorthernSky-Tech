import 'package:drift/drift.dart';

import 'matches_table.dart';

/// Tabel kejadian laga sesuai kontrak data match_events di ARCHITECTURE.md.
@DataClassName('MatchEventRecord')
class MatchEvents extends Table {
  TextColumn get id => text()();
  TextColumn get matchId => text()
      .named('match_id')
      .references(Matches, #id, onDelete: KeyAction.cascade)();
  IntColumn get half => integer()();
  IntColumn get clockMs => integer().named('clock_ms')();
  IntColumn get videoMs => integer().named('video_ms').nullable()();
  TextColumn get team => text()();
  TextColumn get buttonKey => text().named('button_key')();
  TextColumn get label => text()();
  IntColumn get clipStartMs => integer().named('clip_start_ms').nullable()();
  IntColumn get clipEndMs => integer().named('clip_end_ms').nullable()();
  RealColumn get courtX => real().named('court_x').nullable()();
  RealColumn get courtY => real().named('court_y').nullable()();
  BoolColumn get isStarred =>
      boolean().named('is_starred').withDefault(const Constant(false))();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
