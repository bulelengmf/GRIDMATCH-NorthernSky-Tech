import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/button_bank.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';

/// State untuk susunan tombol aktif pada Active Board (global atau per laga).
class ActiveBoardNotifier extends AsyncNotifier<List<TagButtonDefinition>> {
  @override
  Future<List<TagButtonDefinition>> build() async {
    final db = ref.watch(appDatabaseProvider);
    final rows = await (db.select(db.tagPresets)
          ..where((t) => t.matchId.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();

    // Jika belum ada preset tersimpan di SQLite, gunakan 16 tombol default.
    if (rows.isEmpty) {
      return List<TagButtonDefinition>.from(ButtonBank.defaultButtons);
    }

    final resolved = <TagButtonDefinition>[];
    for (final row in rows) {
      final def = ButtonBank.findByKey(row.buttonKey);
      if (def != null) {
        resolved.add(def);
      }
    }
    return resolved;
  }

  /// Menambahkan tombol ke Active Board (atau memindahkannya ke posisi tertentu).
  void addButton(TagButtonDefinition button, {int? targetIndex}) {
    final current = List<TagButtonDefinition>.from(state.valueOrNull ?? []);
    final existingIndex = current.indexWhere((b) => b.key == button.key);

    if (existingIndex != -1) {
      if (targetIndex == null) return;
      final moved = current.removeAt(existingIndex);
      final clampedIndex = targetIndex.clamp(0, current.length);
      current.insert(clampedIndex, moved);
    } else {
      final insertIndex =
          targetIndex != null ? targetIndex.clamp(0, current.length) : current.length;
      current.insert(insertIndex, button);
    }

    state = AsyncData(current);
  }

  /// Menghapus tombol dari Active Board.
  void removeButton(String buttonKey) {
    final current = List<TagButtonDefinition>.from(state.valueOrNull ?? []);
    current.removeWhere((b) => b.key == buttonKey);
    state = AsyncData(current);
  }

  /// Mengubah urutan tombol di dalam Active Board.
  void reorderButtons(int oldIndex, int newIndex) {
    final current = List<TagButtonDefinition>.from(state.valueOrNull ?? []);
    if (oldIndex < 0 ||
        oldIndex >= current.length ||
        newIndex < 0 ||
        newIndex >= current.length) {
      return;
    }
    final item = current.removeAt(oldIndex);
    current.insert(newIndex, item);
    state = AsyncData(current);
  }

  /// Mengembalikan susunan ke 16 tombol default.
  void resetToDefault() {
    state = AsyncData(List<TagButtonDefinition>.from(ButtonBank.defaultButtons));
  }

  /// Mengosongkan seluruh tombol di Active Board.
  void clearAll() {
    state = const AsyncData([]);
  }

  /// Menyimpan susunan tombol aktif ke tabel tag_presets di Drift (SQLite).
  Future<void> saveLayout({String? matchId}) async {
    final buttons = state.valueOrNull ?? [];
    final db = ref.read(appDatabaseProvider);

    await db.transaction(() async {
      if (matchId == null) {
        await (db.delete(db.tagPresets)..where((t) => t.matchId.isNull())).go();
      } else {
        await (db.delete(db.tagPresets)..where((t) => t.matchId.equals(matchId)))
            .go();
      }

      await db.batch((batch) {
        batch.insertAll(
          db.tagPresets,
          [
            for (var i = 0; i < buttons.length; i++)
              TagPresetsCompanion.insert(
                matchId: Value(matchId),
                buttonKey: buttons[i].key,
                sortOrder: i,
                category: buttons[i].category.name,
              ),
          ],
        );
      });
    });
  }
}

/// Provider Riverpod untuk Active Board yang dapat di-drag & drop.
final activeBoardProvider =
    AsyncNotifierProvider<ActiveBoardNotifier, List<TagButtonDefinition>>(
  ActiveBoardNotifier.new,
);
