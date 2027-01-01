import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/platform/local_video_picker.dart';
import '../../matches/application/match_setup_provider.dart';

/// Filter babak pada Halftime Review.
enum HalfFilter {
  firstHalf('1st Half', 1),
  secondHalf('2nd Half', 2),
  all('All', null);

  const HalfFilter(this.label, this.halfValue);

  final String label;
  final int? halfValue;
}

/// State UI untuk HalftimeReviewScreen.
class HalftimeReviewState {
  const HalftimeReviewState({
    this.halfFilter = HalfFilter.all,
    this.selectedEventIdForPin,
    this.isAttachingVideo = false,
    this.errorMessage,
  });

  final HalfFilter halfFilter;
  final String? selectedEventIdForPin;
  final bool isAttachingVideo;
  final String? errorMessage;

  HalftimeReviewState copyWith({
    HalfFilter? halfFilter,
    String? selectedEventIdForPin,
    bool clearSelectedEventForPin = false,
    bool? isAttachingVideo,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return HalftimeReviewState(
      halfFilter: halfFilter ?? this.halfFilter,
      selectedEventIdForPin: clearSelectedEventForPin
          ? null
          : (selectedEventIdForPin ?? this.selectedEventIdForPin),
      isAttachingVideo: isAttachingVideo ?? this.isAttachingVideo,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Notifier Riverpod pengelola filter babak, penempatan pin peta lapangan, & video attach.
class HalftimeReviewNotifier
    extends AutoDisposeFamilyNotifier<HalftimeReviewState, String> {
  @override
  HalftimeReviewState build(String arg) => const HalftimeReviewState();

  void setHalfFilter(HalfFilter filter) {
    state = state.copyWith(halfFilter: filter, clearErrorMessage: true);
  }

  void selectEventForPin(String? eventId) {
    state = state.copyWith(
      selectedEventIdForPin: eventId,
      clearSelectedEventForPin: eventId == null,
      clearErrorMessage: true,
    );
  }

  /// Menyimpan koordinat titik lapangan (0.0-1.0) secara manual ke Drift.
  Future<void> placeCourtPin({
    required String eventId,
    required double courtX,
    required double courtY,
  }) async {
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.matchEvents)..where((t) => t.id.equals(eventId)))
        .write(
      MatchEventsCompanion(
        courtX: Value(courtX.clamp(0.0, 1.0)),
        courtY: Value(courtY.clamp(0.0, 1.0)),
      ),
    );
  }

  /// Memilih file .mp4 lokal via SAF Persistable URI dan menautkannya ke laga.
  Future<String?> attachLocalMp4() async {
    state = state.copyWith(isAttachingVideo: true, clearErrorMessage: true);
    final picked = await LocalVideoPicker.pickMp4();

    if (picked.wasCancelled) {
      state = state.copyWith(isAttachingVideo: false);
      return null;
    }

    if (picked.errorMessage != null || picked.file == null) {
      state = state.copyWith(
        isAttachingVideo: false,
        errorMessage: picked.errorMessage ?? 'Failed to open local video picker.',
      );
      return null;
    }

    await ref.read(matchRepositoryProvider).attachVideoUri(
          matchId: arg,
          videoUri: picked.file!.uri,
        );

    state = state.copyWith(isAttachingVideo: false, clearErrorMessage: true);
    return picked.file!.name;
  }
}

final halftimeReviewProvider = AutoDisposeNotifierProvider.family<
    HalftimeReviewNotifier, HalftimeReviewState, String>(
  HalftimeReviewNotifier.new,
);
