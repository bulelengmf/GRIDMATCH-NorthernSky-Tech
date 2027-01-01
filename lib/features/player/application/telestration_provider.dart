import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// 4 alat coret video sesuai DESIGN_SYSTEM.md & SCREENS.md.
enum TelestrationTool {
  freehand('freehand', 'Freehand'),
  box('box', 'Box'),
  circle('circle', 'Circle'),
  arrow('arrow', 'Arrow');

  const TelestrationTool(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static TelestrationTool fromDb(String value) {
    return TelestrationTool.values.firstWhere(
      (t) => t.dbValue == value,
      orElse: () => TelestrationTool.freehand,
    );
  }
}

/// 3 warna coret video sesuai DESIGN_SYSTEM.md (Yellow, Red, White).
enum TelestrationColor {
  yellow('#FACC15', AppColors.telestrationYellow, 'Yellow'),
  red('#EF4444', AppColors.telestrationRed, 'Red'),
  white('#FFFFFF', AppColors.telestrationWhite, 'White');

  const TelestrationColor(this.hex, this.color, this.label);

  final String hex;
  final Color color;
  final String label;

  static TelestrationColor fromHex(String hex) {
    return TelestrationColor.values.firstWhere(
      (c) => c.hex.toUpperCase() == hex.toUpperCase(),
      orElse: () => TelestrationColor.yellow,
    );
  }
}

/// Representasi satu vektor coretan ter-normalisasi (0.0–1.0) di atas video.
class TelestrationStroke {
  const TelestrationStroke({
    this.dbId,
    required this.tool,
    required this.colorHex,
    this.strokeWidth = AppSpacing.telestrationStroke,
    required this.points,
    this.videoMs = 0,
  });

  final int? dbId;
  final TelestrationTool tool;
  final String colorHex;
  final double strokeWidth;
  final List<Offset> points;
  final int videoMs;

  Color get color => TelestrationColor.fromHex(colorHex).color;

  String encodePointsJson() {
    final encoded = points
        .map((p) => [
              double.parse(p.dx.toStringAsFixed(4)),
              double.parse(p.dy.toStringAsFixed(4)),
            ])
        .toList();
    return jsonEncode(encoded);
  }

  static List<Offset> decodePointsJson(String raw) {
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<List<dynamic>>()
          .where((pair) => pair.length >= 2)
          .map(
            (pair) => Offset(
              (pair[0] as num).toDouble(),
              (pair[1] as num).toDouble(),
            ),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

/// State kanvas telestration aktif untuk satu event.
class TelestrationState {
  const TelestrationState({
    this.strokes = const [],
    this.activeStroke,
    this.selectedTool = TelestrationTool.freehand,
    this.selectedColor = TelestrationColor.yellow,
    this.stylusOnly = false,
    this.isLoading = true,
  });

  final List<TelestrationStroke> strokes;
  final TelestrationStroke? activeStroke;
  final TelestrationTool selectedTool;
  final TelestrationColor selectedColor;

  /// Jika true, hanya input PointerDeviceKind.stylus yang menggambar (palm rejection).
  final bool stylusOnly;
  final bool isLoading;

  TelestrationState copyWith({
    List<TelestrationStroke>? strokes,
    TelestrationStroke? activeStroke,
    bool clearActiveStroke = false,
    TelestrationTool? selectedTool,
    TelestrationColor? selectedColor,
    bool? stylusOnly,
    bool? isLoading,
  }) {
    return TelestrationState(
      strokes: strokes ?? this.strokes,
      activeStroke:
          clearActiveStroke ? null : (activeStroke ?? this.activeStroke),
      selectedTool: selectedTool ?? this.selectedTool,
      selectedColor: selectedColor ?? this.selectedColor,
      stylusOnly: stylusOnly ?? this.stylusOnly,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Notifier Riverpod pengelola coretan vektor & sinkronisasi ke tabel event_drawings.
class TelestrationNotifier
    extends AutoDisposeFamilyNotifier<TelestrationState, String> {
  @override
  TelestrationState build(String arg) {
    _loadExistingDrawings(arg);
    return const TelestrationState();
  }

  Future<void> _loadExistingDrawings(String eventId) async {
    try {
      final db = ref.read(appDatabaseProvider);
      final rows = await (db.select(db.eventDrawings)
            ..where((t) => t.eventId.equals(eventId))
            ..orderBy([(t) => OrderingTerm(expression: t.id)]))
          .get();

      final loaded = rows
          .map(
            (row) => TelestrationStroke(
              dbId: row.id,
              tool: TelestrationTool.fromDb(row.tool),
              colorHex: row.colorHex,
              strokeWidth: row.strokeWidth,
              videoMs: row.videoMs,
              points: TelestrationStroke.decodePointsJson(row.pointsJson),
            ),
          )
          .where((s) => s.points.isNotEmpty)
          .toList();

      state = state.copyWith(strokes: loaded, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void selectTool(TelestrationTool tool) {
    state = state.copyWith(selectedTool: tool);
  }

  void selectColor(TelestrationColor color) {
    state = state.copyWith(selectedColor: color);
  }

  void toggleStylusOnly() {
    state = state.copyWith(stylusOnly: !state.stylusOnly);
  }

  void startStroke(Offset normalizedPoint, {int videoMs = 0}) {
    final clamped = Offset(
      normalizedPoint.dx.clamp(0.0, 1.0),
      normalizedPoint.dy.clamp(0.0, 1.0),
    );
    state = state.copyWith(
      activeStroke: TelestrationStroke(
        tool: state.selectedTool,
        colorHex: state.selectedColor.hex,
        points: [clamped],
        videoMs: videoMs,
      ),
    );
  }

  void updateStroke(Offset normalizedPoint) {
    final active = state.activeStroke;
    if (active == null) return;

    final clamped = Offset(
      normalizedPoint.dx.clamp(0.0, 1.0),
      normalizedPoint.dy.clamp(0.0, 1.0),
    );

    // Untuk Box, Circle, Arrow cukup simpan titik awal & titik akhir.
    final nextPoints = active.tool == TelestrationTool.freehand
        ? [...active.points, clamped]
        : [active.points.first, clamped];

    state = state.copyWith(
      activeStroke: TelestrationStroke(
        tool: active.tool,
        colorHex: active.colorHex,
        strokeWidth: active.strokeWidth,
        points: nextPoints,
        videoMs: active.videoMs,
      ),
    );
  }

  /// Menyelesaikan coretan dan menyimpannya ke tabel event_drawings di Drift.
  Future<void> endStroke() async {
    final active = state.activeStroke;
    if (active == null) return;

    if (active.points.length < 2 && active.tool != TelestrationTool.freehand) {
      state = state.copyWith(clearActiveStroke: true);
      return;
    }

    final db = ref.read(appDatabaseProvider);
    final insertedId = await db.into(db.eventDrawings).insert(
          EventDrawingsCompanion.insert(
            eventId: arg,
            videoMs: active.videoMs,
            tool: active.tool.dbValue,
            colorHex: active.colorHex,
            strokeWidth: Value(active.strokeWidth),
            pointsJson: active.encodePointsJson(),
          ),
        );

    final savedStroke = TelestrationStroke(
      dbId: insertedId,
      tool: active.tool,
      colorHex: active.colorHex,
      strokeWidth: active.strokeWidth,
      points: active.points,
      videoMs: active.videoMs,
    );

    state = state.copyWith(
      strokes: [...state.strokes, savedStroke],
      clearActiveStroke: true,
    );
  }

  /// Menghapus coretan terakhir dari kanvas dan tabel event_drawings.
  Future<void> undoLastStroke() async {
    if (state.strokes.isEmpty) return;
    final nextStrokes = List<TelestrationStroke>.from(state.strokes);
    final removed = nextStrokes.removeLast();
    state = state.copyWith(strokes: nextStrokes);

    if (removed.dbId != null) {
      final db = ref.read(appDatabaseProvider);
      await (db.delete(db.eventDrawings)
            ..where((t) => t.id.equals(removed.dbId!)))
          .go();
    }
  }

  /// Menghapus seluruh coretan milik event ini dari kanvas dan database.
  Future<void> clearAll() async {
    if (state.strokes.isEmpty && state.activeStroke == null) return;
    state = state.copyWith(strokes: const [], clearActiveStroke: true);

    final db = ref.read(appDatabaseProvider);
    await (db.delete(db.eventDrawings)..where((t) => t.eventId.equals(arg)))
        .go();
  }
}

final telestrationProvider = AutoDisposeNotifierProvider.family<
    TelestrationNotifier, TelestrationState, String>(
  TelestrationNotifier.new,
);
