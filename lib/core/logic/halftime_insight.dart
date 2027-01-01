import 'package:flutter/material.dart';

import '../config/button_bank.dart';
import '../database/app_database.dart';
import '../theme/app_colors.dart';

/// Baris statistik perbandingan Home vs Opponent pada Halftime Review.
class HalftimeStatSummary {
  const HalftimeStatSummary({
    required this.key,
    required this.label,
    required this.accentColor,
    required this.homeEvents,
    required this.opponentEvents,
  });

  final String key;
  final String label;
  final Color accentColor;
  final List<MatchEventRecord> homeEvents;
  final List<MatchEventRecord> opponentEvents;

  int get homeCount => homeEvents.length;
  int get opponentCount => opponentEvents.length;
}

/// Mesin aturan lokal (IF/THEN, 100% offline) untuk kesimpulan jeda & Top 3 Clips.
abstract final class HalftimeInsightEngine {
  static const Set<String> _shotKeys = {
    'goal',
    'shot_saved',
    'shot_blocked',
    'shot_off_target',
    'penalty',
    'ten_meter_penalty',
  };

  static const Set<String> _setPieceKeys = {
    'kick_in',
    'corner_kick',
    'free_kick',
    'kick_in_short',
    'kick_in_medium',
    'kick_in_far',
    'corner_near_post',
    'corner_far_post',
    'corner_second_line',
    'free_kick_direct',
    'free_kick_indirect',
  };

  /// Menyusun angka utama Home vs Opponent berdasarkan kejadian dan tombol aktif.
  static List<HalftimeStatSummary> buildStatSummaries(
    List<MatchEventRecord> events,
  ) {
    List<MatchEventRecord> filterBy(bool Function(MatchEventRecord e) test) =>
        events.where(test).toList();

    final goalsHome = filterBy((e) => e.team == 'home' && e.buttonKey == 'goal');
    final goalsOpp =
        filterBy((e) => e.team == 'opponent' && e.buttonKey == 'goal');

    final shotsHome =
        filterBy((e) => e.team == 'home' && _shotKeys.contains(e.buttonKey));
    final shotsOpp = filterBy(
      (e) => e.team == 'opponent' && _shotKeys.contains(e.buttonKey),
    );

    final turnoversHome =
        filterBy((e) => e.team == 'home' && e.buttonKey == 'turnover');
    final turnoversOpp =
        filterBy((e) => e.team == 'opponent' && e.buttonKey == 'turnover');

    final foulsHome =
        filterBy((e) => e.team == 'home' && e.buttonKey == 'foul');
    final foulsOpp =
        filterBy((e) => e.team == 'opponent' && e.buttonKey == 'foul');

    final setPiecesHome = filterBy(
      (e) => e.team == 'home' && _setPieceKeys.contains(e.buttonKey),
    );
    final setPiecesOpp = filterBy(
      (e) => e.team == 'opponent' && _setPieceKeys.contains(e.buttonKey),
    );

    return [
      HalftimeStatSummary(
        key: 'goals',
        label: 'Goals',
        accentColor: AppColors.goalPrimary,
        homeEvents: goalsHome,
        opponentEvents: goalsOpp,
      ),
      HalftimeStatSummary(
        key: 'shots',
        label: 'Shots',
        accentColor: AppColors.attackPrimary,
        homeEvents: shotsHome,
        opponentEvents: shotsOpp,
      ),
      HalftimeStatSummary(
        key: 'turnovers',
        label: 'Turnovers',
        accentColor: AppColors.foulPrimary,
        homeEvents: turnoversHome,
        opponentEvents: turnoversOpp,
      ),
      HalftimeStatSummary(
        key: 'fouls',
        label: 'Fouls',
        accentColor: AppColors.foulPrimary,
        homeEvents: foulsHome,
        opponentEvents: foulsOpp,
      ),
      HalftimeStatSummary(
        key: 'set_pieces',
        label: 'Set Pieces',
        accentColor: AppColors.restartPrimary,
        homeEvents: setPiecesHome,
        opponentEvents: setPiecesOpp,
      ),
    ];
  }

  /// Menghasilkan 1-2 kalimat kesimpulan otomatis berbasis aturan IF/THEN lokal.
  static List<String> generateInsights(
    List<MatchEventRecord> events, {
    required String homeName,
    required String opponentName,
  }) {
    if (events.isEmpty) {
      return const [
        'No events recorded yet — tag moments during the half to generate insights.',
      ];
    }

    final insights = <String>[];

    // Aturan 1: Korelasi Turnover Home -> Tembakan Opponent (dalam jeda <= 20 detik).
    final homeTurnovers = events
        .where((e) => e.team == 'home' && e.buttonKey == 'turnover')
        .toList();
    final oppShots = events
        .where((e) => e.team == 'opponent' && _shotKeys.contains(e.buttonKey))
        .toList();

    var oppShotsAfterTurnover = 0;
    for (final shot in oppShots) {
      final afterTurnover = homeTurnovers.any(
        (t) =>
            t.half == shot.half &&
            shot.clockMs >= t.clockMs &&
            (shot.clockMs - t.clockMs) <= 20000,
      );
      if (afterTurnover) oppShotsAfterTurnover++;
    }

    if (oppShotsAfterTurnover >= 2 && oppShots.isNotEmpty) {
      insights.add(
        '$oppShotsAfterTurnover of ${oppShots.length} $opponentName shots occurred after a turnover.',
      );
    }

    // Aturan 2: Peringatan akumulasi Foul mendekati penalti 10m (>= 4 foul).
    final homeFouls =
        events.where((e) => e.team == 'home' && e.buttonKey == 'foul').length;
    final oppFouls = events
        .where((e) => e.team == 'opponent' && e.buttonKey == 'foul')
        .length;

    if (homeFouls >= 4) {
      insights.add(
        '$homeName committed $homeFouls fouls — close to the 10m penalty limit.',
      );
    } else if (oppFouls >= 4) {
      insights.add(
        '$opponentName committed $oppFouls fouls — push for 10m penalty opportunities.',
      );
    }

    // Aturan 3: Peluang tanpa gol atau ringkasan tembakan vs turnover.
    if (insights.length < 2) {
      final homeShots = events
          .where((e) => e.team == 'home' && _shotKeys.contains(e.buttonKey))
          .length;
      final homeGoals = events
          .where((e) => e.team == 'home' && e.buttonKey == 'goal')
          .length;

      if (homeShots >= 3 && homeGoals == 0) {
        insights.add(
          '$homeName created $homeShots shots without converting a goal yet.',
        );
      } else if (insights.isEmpty) {
        insights.add(
          '$homeName recorded $homeShots shots and ${homeTurnovers.length} turnovers in this period.',
        );
      }
    }

    return insights.take(2).toList();
  }

  /// Memilih maksimal 3 klip sorotan teratas (Star -> Goal -> Turnover -> Chance/Set Piece).
  static List<MatchEventRecord> selectTop3Highlights(
    List<MatchEventRecord> events,
  ) {
    if (events.isEmpty) return const [];

    int priorityScore(MatchEventRecord e) {
      var score = 0;
      if (e.isStarred) score += 1000;
      if (e.buttonKey == 'goal') {
        score += 300;
      } else if (e.buttonKey == 'turnover') {
        score += 200;
      } else if (_shotKeys.contains(e.buttonKey) ||
          _setPieceKeys.contains(e.buttonKey)) {
        score += 100;
      }
      return score;
    }

    final sorted = List<MatchEventRecord>.from(events)
      ..sort((a, b) {
        final diff = priorityScore(b).compareTo(priorityScore(a));
        if (diff != 0) return diff;
        return b.clockMs.compareTo(a.clockMs);
      });

    return sorted.take(3).toList();
  }

  /// Mengambil warna kategori tombol untuk pin Manual Court Map.
  static Color colorForEvent(MatchEventRecord event) {
    return ButtonBank.findByKey(event.buttonKey)?.accentColor ??
        AppColors.attackPrimary;
  }
}
