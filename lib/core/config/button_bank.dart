import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Kategori warna semantik tombol tagging sesuai DESIGN_SYSTEM.md.
enum TagCategory {
  goalScoring(
    label: 'Goal & Scoring',
    primaryColor: AppColors.goalPrimary,
    softTintColor: AppColors.goalSoft,
    shadowColor: AppColors.goalShadow,
  ),
  attackChances(
    label: 'Attack & Chances',
    primaryColor: AppColors.attackPrimary,
    softTintColor: AppColors.attackSoft,
    shadowColor: AppColors.attackShadow,
  ),
  defensePressure(
    label: 'Defense & Pressure',
    primaryColor: AppColors.defensePrimary,
    softTintColor: AppColors.defenseSoft,
    shadowColor: AppColors.defenseShadow,
  ),
  restartsSetPieces(
    label: 'Restarts / Set Pieces',
    primaryColor: AppColors.restartPrimary,
    softTintColor: AppColors.restartSoft,
    shadowColor: AppColors.restartShadow,
  ),
  foulsCardsTurnover(
    label: 'Fouls, Cards & Turnover',
    primaryColor: AppColors.foulPrimary,
    softTintColor: AppColors.foulSoft,
    shadowColor: AppColors.foulShadow,
  ),
  specialGk(
    label: 'Special Situations / GK',
    primaryColor: AppColors.specialPrimary,
    softTintColor: AppColors.specialSoft,
    shadowColor: AppColors.specialShadow,
  );

  const TagCategory({
    required this.label,
    required this.primaryColor,
    required this.softTintColor,
    required this.shadowColor,
  });

  final String label;
  final Color primaryColor;
  final Color softTintColor;
  final Color shadowColor;
}

/// Definisi satu tombol pada Button Bank & Active Board.
class TagButtonDefinition {
  const TagButtonDefinition({
    required this.key,
    required this.label,
    required this.category,
    this.isDefault = false,
    this.isTwoTap = false,
    this.leadMs = 6000,
    this.lagMs = 3000,
    this.incrementsScore = false,
    this.isAccumulativeFoul = false,
    this.customAccentColor,
  });

  final String key;
  final String label;
  final TagCategory category;
  final bool isDefault;

  /// True untuk fase berdurasi panjang (Start/End), false untuk 1-tap Lead/Lag.
  final bool isTwoTap;

  /// Rentang sebelum klik (ms) untuk kejadian 1-tap.
  final int leadMs;

  /// Rentang sesudah klik (ms) untuk kejadian 1-tap.
  final int lagMs;

  /// Otomatis menambah papan skor saat ditekan (khusus Goal).
  final bool incrementsScore;

  /// Membedakan Foul akumulatif (menuju penalti 10m) dari Violation teknis.
  final bool isAccumulativeFoul;

  /// Override warna aksen (mis. Yellow Card / Red Card).
  final Color? customAccentColor;

  Color get accentColor => customAccentColor ?? category.primaryColor;
  Color get softTintColor => category.softTintColor;
  Color get shadowColor => customAccentColor ?? category.shadowColor;
}

/// Kamus lengkap Button Bank GRIDMATCH (16 tombol default + tombol tambahan).
abstract final class ButtonBank {
  /// 16 tombol default pada preset awal sesuai PRD.md.
  static const List<TagButtonDefinition> defaultButtons = [
    TagButtonDefinition(
      key: 'attack',
      label: 'Attack',
      category: TagCategory.attackChances,
      isDefault: true,
      isTwoTap: true,
      leadMs: 0,
      lagMs: 0,
    ),
    TagButtonDefinition(
      key: 'defense',
      label: 'Defense',
      category: TagCategory.defensePressure,
      isDefault: true,
      isTwoTap: true,
      leadMs: 0,
      lagMs: 0,
    ),
    TagButtonDefinition(
      key: 'attack_to_defense',
      label: 'Attack to Defense',
      category: TagCategory.defensePressure,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'defense_to_attack',
      label: 'Defense to Attack',
      category: TagCategory.attackChances,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'goal',
      label: 'Goal',
      category: TagCategory.goalScoring,
      isDefault: true,
      incrementsScore: true,
    ),
    TagButtonDefinition(
      key: 'shot_saved',
      label: 'Shot - Saved',
      category: TagCategory.attackChances,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'shot_blocked',
      label: 'Shot - Blocked',
      category: TagCategory.attackChances,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'shot_off_target',
      label: 'Shot - Off Target',
      category: TagCategory.attackChances,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'turnover',
      label: 'Turnover',
      category: TagCategory.foulsCardsTurnover,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'foul',
      label: 'Foul',
      category: TagCategory.foulsCardsTurnover,
      isDefault: true,
      isAccumulativeFoul: true,
    ),
    TagButtonDefinition(
      key: 'kick_in',
      label: 'Kick-in',
      category: TagCategory.restartsSetPieces,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'corner_kick',
      label: 'Corner Kick',
      category: TagCategory.restartsSetPieces,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'free_kick',
      label: 'Free Kick',
      category: TagCategory.restartsSetPieces,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'kick_off',
      label: 'Kick-off',
      category: TagCategory.restartsSetPieces,
      isDefault: true,
    ),
    TagButtonDefinition(
      key: 'power_play_5v4',
      label: 'Power Play (5v4)',
      category: TagCategory.specialGk,
      isDefault: true,
      isTwoTap: true,
      leadMs: 0,
      lagMs: 0,
    ),
    TagButtonDefinition(
      key: 'def_power_play_4v5',
      label: 'Def. Power Play (4v5)',
      category: TagCategory.specialGk,
      isDefault: true,
      isTwoTap: true,
      leadMs: 0,
      lagMs: 0,
    ),
  ];

  /// Tombol tambahan opsional untuk drag & drop ke Active Board.
  static const List<TagButtonDefinition> additionalButtons = [
    // Cards & Discipline
    TagButtonDefinition(
      key: 'yellow_card',
      label: 'Yellow Card',
      category: TagCategory.foulsCardsTurnover,
      customAccentColor: AppColors.yellowCard,
    ),
    TagButtonDefinition(
      key: 'red_card',
      label: 'Red Card',
      category: TagCategory.foulsCardsTurnover,
      customAccentColor: AppColors.redCard,
    ),
    TagButtonDefinition(
      key: 'penalty',
      label: 'Penalty',
      category: TagCategory.goalScoring,
    ),
    TagButtonDefinition(
      key: 'ten_meter_penalty',
      label: '10m Penalty',
      category: TagCategory.goalScoring,
    ),
    TagButtonDefinition(
      key: 'handball',
      label: 'Handball',
      category: TagCategory.foulsCardsTurnover,
    ),
    TagButtonDefinition(
      key: 'dissent',
      label: 'Dissent',
      category: TagCategory.foulsCardsTurnover,
    ),

    // Technical Violations (terpisah dari Foul akumulatif)
    TagButtonDefinition(
      key: 'violation_4_sec',
      label: 'Violation - 4 Sec',
      category: TagCategory.foulsCardsTurnover,
    ),
    TagButtonDefinition(
      key: 'violation_back_pass',
      label: 'Violation - Back Pass',
      category: TagCategory.foulsCardsTurnover,
    ),
    TagButtonDefinition(
      key: 'violation_kick_in',
      label: 'Violation - Kick-in',
      category: TagCategory.foulsCardsTurnover,
    ),
    TagButtonDefinition(
      key: 'violation_sub',
      label: 'Violation - Sub',
      category: TagCategory.foulsCardsTurnover,
    ),

    // Detailed Restarts
    TagButtonDefinition(
      key: 'kick_in_short',
      label: 'Kick-in Short',
      category: TagCategory.restartsSetPieces,
    ),
    TagButtonDefinition(
      key: 'kick_in_medium',
      label: 'Kick-in Medium',
      category: TagCategory.restartsSetPieces,
    ),
    TagButtonDefinition(
      key: 'kick_in_far',
      label: 'Kick-in Far',
      category: TagCategory.restartsSetPieces,
    ),
    TagButtonDefinition(
      key: 'corner_near_post',
      label: 'Corner - Near Post',
      category: TagCategory.restartsSetPieces,
    ),
    TagButtonDefinition(
      key: 'corner_far_post',
      label: 'Corner - Far Post',
      category: TagCategory.restartsSetPieces,
    ),
    TagButtonDefinition(
      key: 'corner_second_line',
      label: 'Corner - Second Line',
      category: TagCategory.restartsSetPieces,
    ),
    TagButtonDefinition(
      key: 'free_kick_direct',
      label: 'Free Kick - Direct',
      category: TagCategory.restartsSetPieces,
    ),
    TagButtonDefinition(
      key: 'free_kick_indirect',
      label: 'Free Kick - Indirect',
      category: TagCategory.restartsSetPieces,
    ),

    // Detailed Play & GK
    TagButtonDefinition(
      key: '4v3',
      label: '4v3',
      category: TagCategory.specialGk,
    ),
    TagButtonDefinition(
      key: 'gk_cooperation',
      label: 'GK Cooperation',
      category: TagCategory.specialGk,
    ),
    TagButtonDefinition(
      key: 'breaking_pressure',
      label: 'Breaking Pressure',
      category: TagCategory.defensePressure,
    ),
    TagButtonDefinition(
      key: 'individual',
      label: 'Individual',
      category: TagCategory.attackChances,
    ),
    TagButtonDefinition(
      key: 'interception',
      label: 'Interception',
      category: TagCategory.defensePressure,
    ),
    TagButtonDefinition(
      key: 'clearance',
      label: 'Clearance',
      category: TagCategory.defensePressure,
    ),
    TagButtonDefinition(
      key: 'block',
      label: 'Block',
      category: TagCategory.defensePressure,
    ),
    TagButtonDefinition(
      key: 'assist',
      label: 'Assist',
      category: TagCategory.attackChances,
    ),
    TagButtonDefinition(
      key: 'key_pass',
      label: 'Key Pass',
      category: TagCategory.attackChances,
    ),
    TagButtonDefinition(
      key: 'through_pass',
      label: 'Through Pass',
      category: TagCategory.attackChances,
    ),
    TagButtonDefinition(
      key: 'parallel_pass',
      label: 'Parallel Pass',
      category: TagCategory.attackChances,
    ),
    TagButtonDefinition(
      key: 'pivot_play',
      label: 'Pivot Play',
      category: TagCategory.attackChances,
    ),
    TagButtonDefinition(
      key: '1v1_won',
      label: '1v1 Won',
      category: TagCategory.attackChances,
    ),
    TagButtonDefinition(
      key: '1v1_lost',
      label: '1v1 Lost',
      category: TagCategory.foulsCardsTurnover,
    ),
    TagButtonDefinition(
      key: 'gk_catch',
      label: 'GK Catch',
      category: TagCategory.specialGk,
    ),
    TagButtonDefinition(
      key: 'gk_parry',
      label: 'GK Parry',
      category: TagCategory.specialGk,
    ),
    TagButtonDefinition(
      key: 'gk_short_throw',
      label: 'GK Short Throw',
      category: TagCategory.specialGk,
    ),
    TagButtonDefinition(
      key: 'gk_long_throw',
      label: 'GK Long Throw',
      category: TagCategory.specialGk,
    ),
    TagButtonDefinition(
      key: 'gk_rush_out',
      label: 'GK Rush Out',
      category: TagCategory.specialGk,
    ),
    TagButtonDefinition(
      key: 'gk_1v1',
      label: 'GK 1v1',
      category: TagCategory.specialGk,
    ),
  ];

  /// Seluruh tombol di Button Bank (16 default + tombol tambahan).
  static List<TagButtonDefinition> get allButtons => [
        ...defaultButtons,
        ...additionalButtons,
      ];

  static final Map<String, TagButtonDefinition> _byKey = {
    for (final button in allButtons) button.key: button,
  };

  /// Mencari definisi tombol berdasarkan key; mengembalikan null jika tidak ditemukan.
  static TagButtonDefinition? findByKey(String key) => _byKey[key];
}
