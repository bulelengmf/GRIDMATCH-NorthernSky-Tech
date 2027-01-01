import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/event_drawings_table.dart';
import 'tables/match_events_table.dart';
import 'tables/matches_table.dart';
import 'tables/tag_presets_table.dart';

part 'app_database.g.dart';

/// Database SQLite lokal GRIDMATCH berbasis Drift (100% offline).
@DriftDatabase(
  tables: [
    Matches,
    TagPresets,
    MatchEvents,
    EventDrawings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        beforeOpen: (details) async {
          // Aktifkan foreign keys agar cascade delete event & drawings berjalan.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'gridmatch_db');
  }
}
