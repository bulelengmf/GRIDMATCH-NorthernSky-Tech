import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/button_bank.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/logic/clip_math.dart';
import 'match_clock_provider.dart';

/// Pilihan tim aktif saat mengetuk tombol tagging.
enum ActiveTeam {
  home('home', 'Home'),
  opponent('opponent', 'Opponent');

  const ActiveTeam(this.dbValue, this.displayLabel);

  final String dbValue;
  final String displayLabel;
}

/// Informasi fase 2-tap yang sedang aktif berjalan (menunggu tap kedua untuk selesai).
class ActiveTwoTapPhase {
  const ActiveTwoTapPhase({
    required this.buttonKey,
    required this.team,
    required this.startClockMs,
    required this.half,
    this.startVideoPositionMs,
  });

  final String buttonKey;
  final ActiveTeam team;
  final int startClockMs;
  final int half;
  final int? startVideoPositionMs;
}

/// State UI pengontrol tagging per laga (tim aktif, fase 2-tap aktif, pesan toast).
class TaggerUiState {
  const TaggerUiState({
    this.activeTeam = ActiveTeam.home,
    this.activeTwoTap,
    this.lastFeedbackMessage,
    this.feedbackSequence = 0,
  });

  final ActiveTeam activeTeam;
  final ActiveTwoTapPhase? activeTwoTap;
  final String? lastFeedbackMessage;
  final int feedbackSequence;

  TaggerUiState copyWith({
    ActiveTeam? activeTeam,
    ActiveTwoTapPhase? activeTwoTap,
    bool clearActiveTwoTap = false,
    String? lastFeedbackMessage,
    int? feedbackSequence,
  }) {
    return TaggerUiState(
      activeTeam: activeTeam ?? this.activeTeam,
      activeTwoTap:
          clearActiveTwoTap ? null : (activeTwoTap ?? this.activeTwoTap),
      lastFeedbackMessage: lastFeedbackMessage ?? this.lastFeedbackMessage,
      feedbackSequence: feedbackSequence ?? this.feedbackSequence,
    );
  }
}

/// Stream metadata laga tunggal berdasarkan matchId.
final matchByIdStreamProvider =
    StreamProvider.autoDispose.family<MatchRecord?, String>((ref, matchId) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.matches)..where((t) => t.id.equals(matchId)))
      .watchSingleOrNull();
});

/// Daftar tombol aktif untuk laga tertentu (dari TagPresets, fallback ke 16 default).
final matchButtonsProvider = FutureProvider.autoDispose
    .family<List<TagButtonDefinition>, String>((ref, matchId) async {
  final db = ref.watch(appDatabaseProvider);
  final matchRows = await (db.select(db.tagPresets)
        ..where((t) => t.matchId.equals(matchId))
        ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
      .get();

  final rows = matchRows.isNotEmpty
      ? matchRows
      : await (db.select(db.tagPresets)
            ..where((t) => t.matchId.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .get();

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
  return resolved.isEmpty
      ? List<TagButtonDefinition>.from(ButtonBank.defaultButtons)
      : resolved;
});

/// Stream daftar event terbaru di paling atas untuk panel Event Log.
final matchEventsStreamProvider = StreamProvider.autoDispose
    .family<List<MatchEventRecord>, String>((ref, matchId) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.matchEvents)
        ..where((t) => t.matchId.equals(matchId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
        ]))
      .watch();
});

/// Notifier pengelola aksi tagging (1-tap/2-tap, Goal auto-score, Undo, Star).
class EventControllerNotifier
    extends AutoDisposeFamilyNotifier<TaggerUiState, String> {
  @override
  TaggerUiState build(String arg) => const TaggerUiState();

  void setActiveTeam(ActiveTeam team) {
    state = state.copyWith(activeTeam: team);
  }

  Future<void> setMatchHalf(int half) async {
    ref.read(matchClockProvider(arg).notifier).setHalf(half);
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.matches)..where((t) => t.id.equals(arg))).write(
      MatchesCompanion(half: Value(half)),
    );
  }

  /// Koreksi skor manual (+1 atau -1, minimal 0) sesuai PRD.md.
  Future<void> adjustScore({
    required ActiveTeam team,
    required int delta,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final match = await (db.select(db.matches)
          ..where((t) => t.id.equals(arg)))
        .getSingleOrNull();
    if (match == null) return;

    final nextHome = team == ActiveTeam.home
        ? (match.homeScore + delta).clamp(0, 999)
        : match.homeScore;
    final nextOpponent = team == ActiveTeam.opponent
        ? (match.opponentScore + delta).clamp(0, 999)
        : match.opponentScore;

    await (db.update(db.matches)..where((t) => t.id.equals(arg))).write(
      MatchesCompanion(
        homeScore: Value(nextHome),
        opponentScore: Value(nextOpponent),
      ),
    );
  }

  /// Menangani ketukan tombol tagging (1-tap langsung simpan, 2-tap Start/End).
  Future<void> handleButtonTap(
    TagButtonDefinition button, {
    int? activeVideoPositionMs,
  }) async {
    final clockState = ref.read(matchClockProvider(arg));

    if (button.isTwoTap) {
      final active = state.activeTwoTap;

      // Jika tombol 2-tap yang sama sedang aktif, ketuk kedua menutup fase & menyimpan.
      if (active != null && active.buttonKey == button.key) {
        final durationMs =
            (activeVideoPositionMs != null && active.startVideoPositionMs != null)
                ? (activeVideoPositionMs - active.startVideoPositionMs!)
                    .clamp(1000, 3600000)
                : (clockState.elapsedMs - active.startClockMs)
                    .clamp(1000, 3600000);
        await _insertEvent(
          button: button,
          team: active.team,
          clockMs: active.startClockMs,
          half: active.half,
          phaseDurationMs: durationMs,
          activeVideoPositionMs: active.startVideoPositionMs,
        );
        state = state.copyWith(
          clearActiveTwoTap: true,
          lastFeedbackMessage:
              'Saved · ${formatClockMs(active.startVideoPositionMs ?? active.startClockMs)}',
          feedbackSequence: state.feedbackSequence + 1,
        );
        return;
      }

      // Mulai fase 2-tap baru (atau ganti fase aktif bila mengetuk tombol 2-tap lain).
      state = state.copyWith(
        activeTwoTap: ActiveTwoTapPhase(
          buttonKey: button.key,
          team: state.activeTeam,
          startClockMs: clockState.elapsedMs,
          half: clockState.half,
          startVideoPositionMs: activeVideoPositionMs,
        ),
        lastFeedbackMessage:
            'Started ${button.label} · ${formatClockMs(activeVideoPositionMs ?? clockState.elapsedMs)}',
        feedbackSequence: state.feedbackSequence + 1,
      );
      return;
    }

    // Kejadian 1-tap langsung tersimpan utuh ke SQLite.
    await _insertEvent(
      button: button,
      team: state.activeTeam,
      clockMs: clockState.elapsedMs,
      half: clockState.half,
      activeVideoPositionMs: activeVideoPositionMs,
    );

    state = state.copyWith(
      lastFeedbackMessage:
          'Saved · ${formatClockMs(activeVideoPositionMs ?? clockState.elapsedMs)}',
      feedbackSequence: state.feedbackSequence + 1,
    );
  }

  Future<void> _insertEvent({
    required TagButtonDefinition button,
    required ActiveTeam team,
    required int clockMs,
    required int half,
    int? phaseDurationMs,
    int? activeVideoPositionMs,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final now = DateTime.now();
    final eventId = 'evt_${now.microsecondsSinceEpoch}';

    await db.transaction(() async {
      final match = await (db.select(db.matches)
            ..where((t) => t.id.equals(arg)))
          .getSingleOrNull();

      final hasVideoOrOffset = match != null &&
          ((match.videoUri != null && match.videoUri!.isNotEmpty) ||
              match.kickoffOffsetMs != 0);

      // Pada mode Post-Match, gunakan posisi video aktif bila tersedia agar selaras frame.
      final ClipRange? clipRange = activeVideoPositionMs != null
          ? ClipMath.computeClipRange(
              clockMs: activeVideoPositionMs,
              kickoffOffsetMs: 0,
              leadMs: button.leadMs,
              lagMs: button.lagMs,
              phaseDurationMs: phaseDurationMs,
            )
          : (hasVideoOrOffset
              ? ClipMath.computeClipRange(
                  clockMs: clockMs,
                  kickoffOffsetMs: match.kickoffOffsetMs,
                  leadMs: button.leadMs,
                  lagMs: button.lagMs,
                  phaseDurationMs: phaseDurationMs,
                )
              : null);

      await db.into(db.matchEvents).insert(
            MatchEventsCompanion.insert(
              id: eventId,
              matchId: arg,
              half: half,
              clockMs: clockMs,
              videoMs: Value(clipRange?.targetVideoMs),
              team: team.dbValue,
              buttonKey: button.key,
              label: button.label,
              clipStartMs: Value(clipRange?.clipStartMs),
              clipEndMs: Value(clipRange?.clipEndMs),
              isStarred: Value(button.incrementsScore),
              createdAt: Value(now),
            ),
          );

      // Tambah papan skor otomatis jika tombol Goal ditekan.
      if (button.incrementsScore && match != null) {
        await (db.update(db.matches)..where((t) => t.id.equals(arg))).write(
          MatchesCompanion(
            homeScore: Value(
              team == ActiveTeam.home ? match.homeScore + 1 : match.homeScore,
            ),
            opponentScore: Value(
              team == ActiveTeam.opponent
                  ? match.opponentScore + 1
                  : match.opponentScore,
            ),
          ),
        );
      }
    });
  }

  /// Menghapus kejadian terakhir (Undo) dan mengoreksi skor jika kejadian tsb Goal.
  Future<bool> undoLastTag() async {
    final db = ref.read(appDatabaseProvider);
    final latest = await (db.select(db.matchEvents)
          ..where((t) => t.matchId.equals(arg))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ])
          ..limit(1))
        .getSingleOrNull();

    if (latest == null) return false;

    final buttonDef = ButtonBank.findByKey(latest.buttonKey);

    await db.transaction(() async {
      await (db.delete(db.matchEvents)..where((t) => t.id.equals(latest.id)))
          .go();

      if (buttonDef?.incrementsScore == true) {
        final match = await (db.select(db.matches)
              ..where((t) => t.id.equals(arg)))
            .getSingleOrNull();
        if (match != null) {
          await (db.update(db.matches)..where((t) => t.id.equals(arg))).write(
            MatchesCompanion(
              homeScore: Value(
                latest.team == ActiveTeam.home.dbValue
                    ? (match.homeScore - 1).clamp(0, 999)
                    : match.homeScore,
              ),
              opponentScore: Value(
                latest.team == ActiveTeam.opponent.dbValue
                    ? (match.opponentScore - 1).clamp(0, 999)
                    : match.opponentScore,
              ),
            ),
          );
        }
      }
    });

    state = state.copyWith(
      lastFeedbackMessage: 'Undone · ${latest.label}',
      feedbackSequence: state.feedbackSequence + 1,
    );
    return true;
  }

  /// Menandai atau menghapus tanda bintang sorotan jeda pada Event Log.
  Future<void> toggleStar(MatchEventRecord event) async {
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.matchEvents)..where((t) => t.id.equals(event.id)))
        .write(
      MatchEventsCompanion(isStarred: Value(!event.isStarred)),
    );
  }
}

final eventControllerProvider =
    AutoDisposeNotifierProvider.family<EventControllerNotifier, TaggerUiState,
        String>(
  EventControllerNotifier.new,
);
