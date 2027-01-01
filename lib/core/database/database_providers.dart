import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Provider tunggal instance AppDatabase (Drift SQLite) untuk seluruh aplikasi.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Stream daftar laga terbaru untuk MatchListScreen.
final matchesStreamProvider = StreamProvider<List<MatchRecord>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.matches)
        ..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]))
      .watch();
});
