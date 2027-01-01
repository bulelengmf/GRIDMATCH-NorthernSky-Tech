import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/button_bank.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/logic/clip_math.dart';
import '../../../core/platform/local_video_picker.dart';

/// Mode sumber video pada layar Setup Laga.
enum MatchVideoMode {
  liveWithoutVideo,
  postMatchVideo,
}

/// State untuk form MatchSetupScreen.
class MatchSetupState {
  const MatchSetupState({
    this.homeName = 'Home',
    this.opponentName = 'Opponent',
    this.half = 1,
    this.videoMode = MatchVideoMode.liveWithoutVideo,
    this.videoUri,
    this.videoFileName,
    this.videoError,
    this.isPickingVideo = false,
    this.isSaving = false,
  });

  final String homeName;
  final String opponentName;
  final int half;
  final MatchVideoMode videoMode;
  final String? videoUri;
  final String? videoFileName;
  final String? videoError;
  final bool isPickingVideo;
  final bool isSaving;

  MatchSetupState copyWith({
    String? homeName,
    String? opponentName,
    int? half,
    MatchVideoMode? videoMode,
    String? videoUri,
    bool clearVideoUri = false,
    String? videoFileName,
    bool clearVideoFileName = false,
    String? videoError,
    bool clearVideoError = false,
    bool? isPickingVideo,
    bool? isSaving,
  }) {
    return MatchSetupState(
      homeName: homeName ?? this.homeName,
      opponentName: opponentName ?? this.opponentName,
      half: half ?? this.half,
      videoMode: videoMode ?? this.videoMode,
      videoUri: clearVideoUri ? null : (videoUri ?? this.videoUri),
      videoFileName:
          clearVideoFileName ? null : (videoFileName ?? this.videoFileName),
      videoError: clearVideoError ? null : (videoError ?? this.videoError),
      isPickingVideo: isPickingVideo ?? this.isPickingVideo,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

/// Repository untuk operasi CRUD laga pada Drift (SQLite).
class MatchRepository {
  MatchRepository(this._db);

  final AppDatabase _db;

  /// Membuat laga baru beserta preset tombol aktifnya di SQLite.
  Future<MatchRecord> createMatch({
    required String homeName,
    required String opponentName,
    required int half,
    String? videoUri,
    required List<TagButtonDefinition> activeButtons,
  }) async {
    final now = DateTime.now();
    final matchId = 'match_${now.millisecondsSinceEpoch}';
    final cleanHome = homeName.trim().isEmpty ? 'Home' : homeName.trim();
    final cleanOpponent =
        opponentName.trim().isEmpty ? 'Opponent' : opponentName.trim();

    await _db.transaction(() async {
      await _db.into(_db.matches).insert(
            MatchesCompanion.insert(
              id: matchId,
              homeName: cleanHome,
              opponentName: cleanOpponent,
              videoUri: Value(videoUri),
              half: Value(half),
              createdAt: Value(now),
            ),
          );

      if (activeButtons.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.tagPresets,
            [
              for (var i = 0; i < activeButtons.length; i++)
                TagPresetsCompanion.insert(
                  matchId: Value(matchId),
                  buttonKey: activeButtons[i].key,
                  sortOrder: i,
                  category: activeButtons[i].category.name,
                ),
            ],
          );
        });
      }
    });

    return (await (_db.select(_db.matches)
          ..where((t) => t.id.equals(matchId)))
        .getSingle());
  }

  /// Menghapus laga beserta preset tombolnya dari database lokal.
  Future<void> deleteMatch(String matchId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.tagPresets)
            ..where((t) => t.matchId.equals(matchId)))
          .go();
      await (_db.delete(_db.matches)..where((t) => t.id.equals(matchId))).go();
    });
  }

  /// Menautkan referensi URI video lokal ke laga (mode Fake Live -> Post-Match).
  Future<void> attachVideoUri({
    required String matchId,
    required String videoUri,
  }) async {
    await (_db.update(_db.matches)..where((t) => t.id.equals(matchId))).write(
      MatchesCompanion(videoUri: Value(videoUri)),
    );
  }

  /// Menyimpan offset peluit Kick-off (00:00) dan menghitung ulang seluruh klip event.
  Future<void> syncKickoffOffset({
    required String matchId,
    required int kickoffOffsetMs,
    int? videoDurationMs,
  }) async {
    await _db.transaction(() async {
      await (_db.update(_db.matches)..where((t) => t.id.equals(matchId))).write(
        MatchesCompanion(kickoffOffsetMs: Value(kickoffOffsetMs)),
      );

      final events = await (_db.select(_db.matchEvents)
            ..where((t) => t.matchId.equals(matchId)))
          .get();

      for (final evt in events) {
        final def = ButtonBank.findByKey(evt.buttonKey);
        final range = ClipMath.computeClipRange(
          clockMs: evt.clockMs,
          kickoffOffsetMs: kickoffOffsetMs,
          leadMs: def?.leadMs ?? ClipMath.defaultLeadMs,
          lagMs: def?.lagMs ?? ClipMath.defaultLagMs,
          videoDurationMs: videoDurationMs,
        );

        await (_db.update(_db.matchEvents)
              ..where((t) => t.id.equals(evt.id)))
            .write(
          MatchEventsCompanion(
            videoMs: Value(range.targetVideoMs),
            clipStartMs: Value(range.clipStartMs),
            clipEndMs: Value(range.clipEndMs),
          ),
        );
      }
    });
  }
}

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepository(ref.watch(appDatabaseProvider));
});

/// Controller Riverpod untuk MatchSetupScreen (validasi form & pilih URI video lokal).
class MatchSetupNotifier extends AutoDisposeNotifier<MatchSetupState> {
  @override
  MatchSetupState build() => const MatchSetupState();

  void setHomeName(String value) {
    state = state.copyWith(homeName: value);
  }

  void setOpponentName(String value) {
    state = state.copyWith(opponentName: value);
  }

  void setHalf(int half) {
    state = state.copyWith(half: half);
  }

  void setVideoMode(MatchVideoMode mode) {
    state = state.copyWith(
      videoMode: mode,
      clearVideoError: true,
      clearVideoUri: mode == MatchVideoMode.liveWithoutVideo,
      clearVideoFileName: mode == MatchVideoMode.liveWithoutVideo,
    );
  }

  /// Memilih file video .mp4 lokal via SAF Persistable URI tanpa menyalin ke cache.
  Future<void> pickLocalMp4() async {
    state = state.copyWith(isPickingVideo: true, clearVideoError: true);
    final picked = await LocalVideoPicker.pickMp4();

    if (picked.wasCancelled) {
      state = state.copyWith(isPickingVideo: false);
      return;
    }

    if (picked.errorMessage != null || picked.file == null) {
      state = state.copyWith(
        isPickingVideo: false,
        videoError: picked.errorMessage ?? 'Failed to pick local .mp4 file.',
      );
      return;
    }

    state = state.copyWith(
      isPickingVideo: false,
      videoMode: MatchVideoMode.postMatchVideo,
      videoUri: picked.file!.uri,
      videoFileName: picked.file!.name,
      clearVideoError: true,
    );
  }

  void clearSelectedVideo() {
    state = state.copyWith(
      clearVideoUri: true,
      clearVideoFileName: true,
      clearVideoError: true,
    );
  }

  /// Menyimpan laga baru ke Drift dan mengembalikan MatchRecord yang dibuat.
  Future<MatchRecord?> startMatch(List<TagButtonDefinition> activeButtons) async {
    if (state.videoMode == MatchVideoMode.postMatchVideo &&
        (state.videoUri == null || state.videoUri!.isEmpty)) {
      state = state.copyWith(
        videoError: 'Please pick a local .mp4 file or switch to Live / Fake Live.',
      );
      return null;
    }

    if (activeButtons.isEmpty) {
      state = state.copyWith(
        videoError: 'Active Board has 0 buttons. Please add at least 1 button.',
      );
      return null;
    }

    state = state.copyWith(isSaving: true, clearVideoError: true);
    try {
      final repo = ref.read(matchRepositoryProvider);
      final created = await repo.createMatch(
        homeName: state.homeName,
        opponentName: state.opponentName,
        half: state.half,
        videoUri: state.videoMode == MatchVideoMode.postMatchVideo
            ? state.videoUri
            : null,
        activeButtons: activeButtons,
      );
      state = state.copyWith(isSaving: false);
      return created;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        videoError: 'Failed to save match to local database.',
      );
      return null;
    }
  }
}

final matchSetupProvider =
    AutoDisposeNotifierProvider<MatchSetupNotifier, MatchSetupState>(
  MatchSetupNotifier.new,
);
