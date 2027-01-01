import 'package:drift/drift.dart';

/// Tabel susunan tombol aktif hasil drag & drop (preset global atau per laga).
@DataClassName('TagPresetRecord')
class TagPresets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get matchId => text().named('match_id').nullable()();
  TextColumn get buttonKey => text().named('button_key')();
  IntColumn get sortOrder => integer().named('sort_order')();
  TextColumn get category => text()();
}
