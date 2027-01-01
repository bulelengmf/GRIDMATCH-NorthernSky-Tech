import 'package:drift/drift.dart';

/// Tabel metadata pertandingan (100% lokal di tablet).
@DataClassName('MatchRecord')
class Matches extends Table {
  TextColumn get id => text()();
  TextColumn get homeName => text().named('home_name')();
  TextColumn get opponentName => text().named('opponent_name')();
  TextColumn get videoUri => text().named('video_uri').nullable()();
  IntColumn get kickoffOffsetMs =>
      integer().named('kickoff_offset_ms').withDefault(const Constant(0))();
  IntColumn get half => integer().withDefault(const Constant(1))();
  IntColumn get homeScore =>
      integer().named('home_score').withDefault(const Constant(0))();
  IntColumn get opponentScore =>
      integer().named('opponent_score').withDefault(const Constant(0))();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
