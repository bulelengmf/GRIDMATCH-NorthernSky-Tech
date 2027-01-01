import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tactile_surface.dart';
import '../application/match_clock_provider.dart';
import '../application/tagger_provider.dart';

/// Strip papan skor gelap (#0F172A) di bagian atas LiveTaggerScreen.
class ScoreboardStrip extends ConsumerWidget {
  const ScoreboardStrip({
    super.key,
    required this.match,
    required this.onHalftimeReviewTap,
    this.onBackTap,
  });

  final MatchRecord match;
  final VoidCallback onHalftimeReviewTap;
  final VoidCallback? onBackTap;

  Future<void> _showScoreAdjustDialog(
    BuildContext context,
    WidgetRef ref,
    ActiveTeam team,
    String teamName,
    int currentScore,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Adjust $teamName Score'),
        content: Text(
          'Current score: $currentScore',
          style: AppTypography.bodyEventLog,
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () {
              ref
                  .read(eventControllerProvider(match.id).notifier)
                  .adjustScore(team: team, delta: -1);
              Navigator.of(dialogContext).pop();
            },
            icon: const Icon(Icons.remove),
            label: const Text('-1'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              ref
                  .read(eventControllerProvider(match.id).notifier)
                  .adjustScore(team: team, delta: 1);
              Navigator.of(dialogContext).pop();
            },
            icon: const Icon(Icons.add),
            label: const Text('+1'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clockState = ref.watch(matchClockProvider(match.id));
    final clockNotifier = ref.read(matchClockProvider(match.id).notifier);
    final taggerState = ref.watch(eventControllerProvider(match.id));
    final taggerNotifier = ref.read(eventControllerProvider(match.id).notifier);
    final isCompact = MediaQuery.sizeOf(context).width < 1000;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgHeader,
        border: Border(
          bottom: BorderSide(color: AppColors.hudBorder, width: 4),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : AppSpacing.screenMargin,
        vertical: 8,
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Kiri: Tombol back kotak taktil + Papan skor Home vs Opponent
            Tooltip(
              message: 'Back to Matches',
              child: TactileSurface(
                onTap: onBackTap ?? () => Navigator.of(context).maybePop(),
                borderRadius: AppRadius.control,
                backgroundColor: AppColors.hudSurface,
                borderColor: AppColors.hudBorder,
                bevelColor: AppColors.bgHeader,
                borderWidth: 1,
                bevelHeight: 2.0,
                padding: const EdgeInsets.all(7),
                child: const Icon(
                  Icons.arrow_back,
                  size: 19,
                  color: AppColors.bgSurface,
                ),
              ),
            ),
            SizedBox(width: isCompact ? 6 : 10),
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      match.homeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.tagButtonLabel.copyWith(
                        fontSize: isCompact ? 13 : 15,
                        color: AppColors.homeToggle,
                      ),
                    ),
                  ),
                  SizedBox(width: isCompact ? 5 : 8),
                  _ScoreBox(
                    score: match.homeScore,
                    isCompact: isCompact,
                    onTap: () => _showScoreAdjustDialog(
                      context,
                      ref,
                      ActiveTeam.home,
                      match.homeName,
                      match.homeScore,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 3 : 5,
                    ),
                    child: Text(
                      '-',
                      style: AppTypography.matchClock.copyWith(
                        fontSize: isCompact ? 16 : 20,
                        color: AppColors.hudSubText,
                      ),
                    ),
                  ),
                  _ScoreBox(
                    score: match.opponentScore,
                    isCompact: isCompact,
                    onTap: () => _showScoreAdjustDialog(
                      context,
                      ref,
                      ActiveTeam.opponent,
                      match.opponentName,
                      match.opponentScore,
                    ),
                  ),
                  SizedBox(width: isCompact ? 5 : 8),
                  Flexible(
                    child: Text(
                      match.opponentName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.tagButtonLabel.copyWith(
                        fontSize: isCompact ? 13 : 15,
                        color: AppColors.opponentToggle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: isCompact ? 6 : AppSpacing.gap),
            // Tengah + Kanan: Dibungkus FittedBox agar aman di 840dp
            Flexible(
              flex: 0,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Kapsul Jam & Babak
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.hudSurface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.hudBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _HalfPill(
                            label: '1H',
                            selected: clockState.half == 1,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              taggerNotifier.setMatchHalf(1);
                            },
                          ),
                          const SizedBox(width: 3),
                          _HalfPill(
                            label: '2H',
                            selected: clockState.half == 2,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              taggerNotifier.setMatchHalf(2);
                            },
                          ),
                          const SizedBox(width: 8),
                          Text(
                            clockState.formattedTime,
                            style: AppTypography.matchClock.copyWith(
                              fontSize: isCompact ? 19 : 22,
                            ),
                          ),
                          const SizedBox(width: 8),
                          TactileSurface(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              clockNotifier.toggleStartPause();
                            },
                            borderRadius: AppRadius.pill,
                            backgroundColor: clockState.isRunning
                                ? AppColors.goalPrimary
                                : AppColors.clockActive,
                            borderColor: clockState.isRunning
                                ? AppColors.goalPrimary
                                : AppColors.clockActive,
                            bevelColor: clockState.isRunning
                                ? AppColors.scoringLip
                                : AppColors.launchLip,
                            borderWidth: 1,
                            bevelHeight: 3.0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  clockState.isRunning
                                      ? Icons.pause
                                      : Icons.play_arrow,
                                  size: 16,
                                  color: clockState.isRunning
                                      ? AppColors.textPrimary
                                      : AppColors.bgSurface,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  clockState.isRunning ? 'Pause' : 'Start',
                                  style: AppTypography.badgeChipLabel.copyWith(
                                    fontSize: 12,
                                    color: clockState.isRunning
                                        ? AppColors.textPrimary
                                        : AppColors.bgSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isCompact ? 6 : AppSpacing.sm),
                    // Toggle Tim HOME / OPPONENT
                    _TeamToggle(
                      activeTeam: taggerState.activeTeam,
                      onSelect: (team) {
                        HapticFeedback.selectionClick();
                        taggerNotifier.setActiveTeam(team);
                      },
                    ),
                    SizedBox(width: isCompact ? 6 : AppSpacing.sm),
                    // Tombol Undo Putih Ber-Bevel
                    TactileSurface(
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        await taggerNotifier.undoLastTag();
                      },
                      borderRadius: AppRadius.button,
                      backgroundColor: AppColors.undoBackground,
                      borderColor: AppColors.undoBorder,
                      bevelColor: AppColors.cardBevel,
                      borderWidth: 1.5,
                      bevelHeight: 3.0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.undo,
                            size: 17,
                            color: AppColors.undoIcon,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Undo',
                            style: AppTypography.badgeChipLabel.copyWith(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isCompact ? 6 : AppSpacing.sm),
                    // CTA Halftime Review Amber Ber-Bevel
                    TactileSurface(
                      onTap: onHalftimeReviewTap,
                      borderRadius: AppRadius.button,
                      backgroundColor: AppColors.goalPrimary,
                      borderColor: AppColors.goalPrimary,
                      bevelColor: AppColors.scoringLip,
                      borderWidth: 1,
                      bevelHeight: 3.0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.space_dashboard_outlined,
                            size: 17,
                            color: AppColors.textPrimary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Halftime Review',
                            style: AppTypography.badgeChipLabel.copyWith(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBox extends StatelessWidget {
  const _ScoreBox({
    required this.score,
    required this.isCompact,
    required this.onTap,
  });

  final int score;
  final bool isCompact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: Container(
        constraints: BoxConstraints(minWidth: isCompact ? 34 : 40),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 7 : 10,
          vertical: 3,
        ),
        decoration: BoxDecoration(
          color: AppColors.hudSurface,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: AppColors.hudBorder),
        ),
        alignment: Alignment.center,
        child: Text(
          '$score',
          style: AppTypography.scoreboardDigits.copyWith(
            fontSize: isCompact ? 22 : 26,
          ),
        ),
      ),
    );
  }
}

class _HalfPill extends StatelessWidget {
  const _HalfPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.attackPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: AppTypography.badgeChipLabel.copyWith(
            fontSize: 11,
            color: selected ? AppColors.bgSurface : AppColors.hudSubText,
          ),
        ),
      ),
    );
  }
}

class _TeamToggle extends StatelessWidget {
  const _TeamToggle({
    required this.activeTeam,
    required this.onSelect,
  });

  final ActiveTeam activeTeam;
  final ValueChanged<ActiveTeam> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.hudSurface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.hudBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TeamToggleButton(
            label: 'HOME',
            selected: activeTeam == ActiveTeam.home,
            activeColor: AppColors.homeToggle,
            onTap: () => onSelect(ActiveTeam.home),
          ),
          _TeamToggleButton(
            label: 'OPPONENT',
            selected: activeTeam == ActiveTeam.opponent,
            activeColor: AppColors.opponentToggle,
            onTap: () => onSelect(ActiveTeam.opponent),
          ),
        ],
      ),
    );
  }
}

class _TeamToggleButton extends StatelessWidget {
  const _TeamToggleButton({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: AppTypography.badgeChipLabel.copyWith(
            color: selected ? AppColors.textPrimary : AppColors.hudSubText,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
