/// Hasil perhitungan rentang klip virtual (dalam milidetik) pada file video lokal.
class ClipRange {
  const ClipRange({
    required this.targetVideoMs,
    required this.clipStartMs,
    required this.clipEndMs,
  });

  final int targetVideoMs;
  final int clipStartMs;
  final int clipEndMs;
}

/// Mesin hitung murni untuk Lead/Lag klip virtual & sinkronisasi 1 titik Kick-off.
abstract final class ClipMath {
  static const int defaultLeadMs = 6000;
  static const int defaultLagMs = 3000;

  /// Menghitung [targetVideoMs], [clipStartMs], dan [clipEndMs] dari jam laga.
  ///
  /// Untuk kejadian 1-tap: rentang = `[videoMs - leadMs, videoMs + lagMs]`.
  /// Untuk fase 2-tap ([phaseDurationMs] > 0): rentang = `[videoMs, videoMs + phaseDurationMs]`.
  static ClipRange computeClipRange({
    required int clockMs,
    required int kickoffOffsetMs,
    int leadMs = defaultLeadMs,
    int lagMs = defaultLagMs,
    int? phaseDurationMs,
    int? videoDurationMs,
  }) {
    final maxMs = videoDurationMs ?? 0x7fffffff;
    final rawVideoMs = clockMs + kickoffOffsetMs;
    final targetVideoMs = rawVideoMs.clamp(0, maxMs);

    final int rawStartMs;
    final int rawEndMs;

    if (phaseDurationMs != null && phaseDurationMs > 0) {
      rawStartMs = targetVideoMs;
      rawEndMs = targetVideoMs + phaseDurationMs;
    } else {
      rawStartMs = targetVideoMs - leadMs;
      rawEndMs = targetVideoMs + lagMs;
    }

    final clipStartMs = rawStartMs.clamp(0, maxMs);
    final clipEndMs = rawEndMs.clamp(clipStartMs, maxMs);

    return ClipRange(
      targetVideoMs: targetVideoMs,
      clipStartMs: clipStartMs,
      clipEndMs: clipEndMs,
    );
  }

  /// Menghitung offset sinkronisasi dari posisi peluit Kick-off (00:00) di video.
  static int computeKickoffOffset({
    required int videoPositionMs,
    int matchClockMs = 0,
  }) {
    return videoPositionMs - matchClockMs;
  }

  /// Menentukan apakah pemutar klip harus berhenti otomatis di [clipEndMs].
  static bool shouldAutoPauseAtClipEnd({
    required int positionMs,
    required int clipStartMs,
    required int clipEndMs,
    required bool isPlaying,
    required bool hasAutoPausedForClip,
  }) {
    if (!isPlaying || hasAutoPausedForClip) return false;
    if (clipEndMs <= clipStartMs) return false;
    return positionMs >= clipEndMs;
  }
}
