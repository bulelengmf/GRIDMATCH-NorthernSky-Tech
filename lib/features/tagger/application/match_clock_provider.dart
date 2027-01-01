import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State jam pertandingan (stop-clock) untuk satu laga aktif.
class MatchClockState {
  const MatchClockState({
    this.elapsedMs = 0,
    this.isRunning = false,
    this.half = 1,
  });

  final int elapsedMs;
  final bool isRunning;
  final int half;

  /// Format MM:SS dengan leading zero untuk tampilan tabular numbers (tnum).
  String get formattedTime => formatClockMs(elapsedMs);

  MatchClockState copyWith({
    int? elapsedMs,
    bool? isRunning,
    int? half,
  }) {
    return MatchClockState(
      elapsedMs: elapsedMs ?? this.elapsedMs,
      isRunning: isRunning ?? this.isRunning,
      half: half ?? this.half,
    );
  }
}

/// Helper global memformat milidetik menjadi MM:SS.
String formatClockMs(int ms) {
  final totalSeconds = (ms / 1000).floor().clamp(0, 359999);
  final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// Notifier Riverpod pengelola stop-clock akurat per laga (Start/Pause/Half).
class MatchClockNotifier
    extends AutoDisposeFamilyNotifier<MatchClockState, String> {
  Timer? _timer;
  DateTime? _lastTick;

  @override
  MatchClockState build(String arg) {
    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
    });
    return const MatchClockState();
  }

  void setInitialHalf(int half) {
    if (state.half == half) return;
    state = state.copyWith(half: half);
  }

  void toggleStartPause() {
    if (state.isRunning) {
      pause();
    } else {
      start();
    }
  }

  void start() {
    if (state.isRunning) return;
    _lastTick = DateTime.now();
    state = state.copyWith(isRunning: true);

    // Tick setiap 200ms agar tampilan detik responsif tanpa membebani UI.
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final now = DateTime.now();
      final delta = now.difference(_lastTick ?? now).inMilliseconds;
      _lastTick = now;
      if (delta > 0) {
        state = state.copyWith(elapsedMs: state.elapsedMs + delta);
      }
    });
  }

  void pause() {
    if (!state.isRunning) return;
    final now = DateTime.now();
    final delta = now.difference(_lastTick ?? now).inMilliseconds;
    _timer?.cancel();
    _timer = null;
    _lastTick = null;
    state = state.copyWith(
      isRunning: false,
      elapsedMs: state.elapsedMs + (delta > 0 ? delta : 0),
    );
  }

  void setHalf(int half) {
    if (half != 1 && half != 2) return;
    pause();
    state = state.copyWith(half: half);
  }
}

final matchClockProvider = AutoDisposeNotifierProvider.family<
    MatchClockNotifier, MatchClockState, String>(
  MatchClockNotifier.new,
);
