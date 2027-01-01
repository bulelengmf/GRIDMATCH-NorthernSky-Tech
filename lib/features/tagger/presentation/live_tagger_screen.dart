import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/button_bank.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tactical_background.dart';
import '../../../core/theme/tactile_button.dart';
import '../../../core/theme/tactile_surface.dart';
import '../../halftime_review/presentation/halftime_review_screen.dart';
import '../../player/presentation/clip_player_screen.dart';
import '../application/match_clock_provider.dart';
import '../application/tagger_provider.dart';
import 'post_match_mini_player.dart';
import 'scoreboard_strip.dart';

/// Layar 4: Layar Tagging Utama (Scoreboard Strip + Active Board Grid + Event Log).
class LiveTaggerScreen extends ConsumerStatefulWidget {
  const LiveTaggerScreen({
    super.key,
    required this.matchId,
  });

  final String matchId;

  @override
  ConsumerState<LiveTaggerScreen> createState() => _LiveTaggerScreenState();
}

class _LiveTaggerScreenState extends ConsumerState<LiveTaggerScreen> {
  String? _toastMessage;
  Timer? _toastTimer;
  bool _syncedInitialHalf = false;
  int? _activeVideoPositionMs;
  bool _isConfirmingExit = false;

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  Future<void> _confirmExitIfActive() async {
    if (_isConfirmingExit) return;
    final clockState = ref.read(matchClockProvider(widget.matchId));
    final taggerState = ref.read(eventControllerProvider(widget.matchId));
    final hasActiveTagging =
        clockState.isRunning || taggerState.activeTwoTap != null;

    if (!hasActiveTagging) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    _isConfirmingExit = true;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Active Tagging in Progress'),
        content: const Text(
          'The match clock or a 2-tap phase is still running. Pause and leave this screen?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Pause & Leave'),
          ),
        ],
      ),
    );
    _isConfirmingExit = false;

    if (shouldLeave == true && mounted) {
      ref.read(matchClockProvider(widget.matchId).notifier).pause();
      Navigator.of(context).pop();
    }
  }

  void _showCompactToast(String message) {
    _toastTimer?.cancel();
    setState(() => _toastMessage = message);
    _toastTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final matchAsync = ref.watch(matchByIdStreamProvider(widget.matchId));
    final buttonsAsync = ref.watch(matchButtonsProvider(widget.matchId));
    final eventsAsync = ref.watch(matchEventsStreamProvider(widget.matchId));
    final taggerState = ref.watch(eventControllerProvider(widget.matchId));

    ref.listen<TaggerUiState>(
      eventControllerProvider(widget.matchId),
      (previous, next) {
        if (next.feedbackSequence != (previous?.feedbackSequence ?? 0) &&
            next.lastFeedbackMessage != null) {
          _showCompactToast(next.lastFeedbackMessage!);
        }
      },
    );

    return matchAsync.when(
      loading: () => const Scaffold(
        body: TacticalGridBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: AppSpacing.gap),
                Text('Loading match...'),
              ],
            ),
          ),
        ),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: const Text('Live Tagger')),
        body: TacticalGridBackground(
          child: Center(
            child: TactileSurface(
              padding: const EdgeInsets.all(AppSpacing.panelPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.foulPrimary,
                    size: 40,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Unable to load match data.',
                    style: AppTypography.screenTitle,
                  ),
                  const SizedBox(height: AppSpacing.gap),
                  OutlinedButton(
                    onPressed: () =>
                        ref.invalidate(matchByIdStreamProvider(widget.matchId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      data: (match) {
        if (match == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Live Tagger')),
            body: const TacticalGridBackground(
              child: Center(
                child: Text('Match not found in local database.'),
              ),
            ),
          );
        }

        if (!_syncedInitialHalf) {
          _syncedInitialHalf = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              ref
                  .read(matchClockProvider(widget.matchId).notifier)
                  .setInitialHalf(match.half);
            }
          });
        }

        final clockState = ref.watch(matchClockProvider(widget.matchId));
        final hasActiveTagging =
            clockState.isRunning || taggerState.activeTwoTap != null;
        final hasVideo = match.videoUri != null && match.videoUri!.isNotEmpty;
        final screenHeight = MediaQuery.sizeOf(context).height;
        final outerPadding = screenHeight < 640 ? 12.0 : AppSpacing.screenMargin;

        return PopScope(
          canPop: !hasActiveTagging,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _confirmExitIfActive();
            }
          },
          child: Scaffold(
            body: TacticalGridBackground(
              child: Stack(
                children: [
                  Column(
                    children: [
                      // Zona 1 (Atas): Scoreboard Strip
                      ScoreboardStrip(
                        match: match,
                        onBackTap: _confirmExitIfActive,
                        onHalftimeReviewTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => HalftimeReviewScreen(
                                matchId: widget.matchId,
                              ),
                            ),
                          );
                        },
                      ),
                      // Zona 2 & 3: Rasio 3 : 1 (Active Board 75% + Event Log 25%)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(outerPadding),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Zona 2 (Kiri ±75%): Mini Player (Post-Match) + Active Board Grid
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (hasVideo)
                                      PostMatchMiniPlayer(
                                        videoUri: match.videoUri!,
                                        onPositionChanged: (posMs) {
                                          _activeVideoPositionMs = posMs;
                                        },
                                      ),
                                    Expanded(
                                      child: buttonsAsync.when(
                                        loading: () => const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                        error: (_, _) => Center(
                                          child: OutlinedButton(
                                            onPressed: () => ref.invalidate(
                                              matchButtonsProvider(
                                                widget.matchId,
                                              ),
                                            ),
                                            child: const Text(
                                              'Retry Loading Buttons',
                                            ),
                                          ),
                                        ),
                                        data: (buttons) => _ActiveBoardGrid(
                                          buttons: buttons,
                                          activeTwoTap:
                                              taggerState.activeTwoTap,
                                          currentClockMs: clockState.elapsedMs,
                                          onButtonTap: (button) {
                                            ref
                                                .read(
                                                  eventControllerProvider(
                                                    widget.matchId,
                                                  ).notifier,
                                                )
                                                .handleButtonTap(
                                                  button,
                                                  activeVideoPositionMs:
                                                      hasVideo
                                                          ? _activeVideoPositionMs
                                                          : null,
                                                );
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: outerPadding),
                              // Zona 3 (Kanan ±25%): Event Log Ringkas
                              Expanded(
                                flex: 1,
                                child: _EventLogPanel(
                                  eventsAsync: eventsAsync,
                                  onToggleStar: (event) {
                                    HapticFeedback.selectionClick();
                                    ref
                                        .read(
                                          eventControllerProvider(
                                            widget.matchId,
                                          ).notifier,
                                        )
                                        .toggleStar(event);
                                  },
                                  onEventTap: (event) {
                                    HapticFeedback.selectionClick();
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => ClipPlayerScreen(
                                          matchId: widget.matchId,
                                          eventId: event.id,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Toast ringkas non-blocking ("Saved · MM:SS · Label")
                  if (_toastMessage != null)
                    Positioned(
                      bottom: 18,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.bgHeader.withValues(alpha: 0.94),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              border: Border.all(color: AppColors.hudBorder),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.textPrimary
                                      .withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: AppColors.offlineDot,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _toastMessage!,
                                  style: AppTypography.bodyEventLog.copyWith(
                                    color: AppColors.bgSurface,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ActiveBoardGrid extends StatelessWidget {
  const _ActiveBoardGrid({
    required this.buttons,
    required this.activeTwoTap,
    required this.currentClockMs,
    required this.onButtonTap,
  });

  final List<TagButtonDefinition> buttons;
  final ActiveTwoTapPhase? activeTwoTap;
  final int currentClockMs;
  final ValueChanged<TagButtonDefinition> onButtonTap;

  @override
  Widget build(BuildContext context) {
    if (buttons.isEmpty) {
      return TactileSurface(
        borderRadius: AppRadius.panel,
        child: Center(
          child: Text(
            'No active buttons configured for this match.',
            style: AppTypography.bodyEventLog.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = buttons.length <= 4
            ? 2
            : (buttons.length <= 6
                ? 3
                : (constraints.maxWidth >= 600 ? 4 : 3));
        final rowCount = (buttons.length / crossAxisCount).ceil();
        final gap = constraints.maxHeight < 460 ? 8.0 : AppSpacing.gap;
        final availableHeight =
            constraints.maxHeight - (gap * (rowCount - 1).clamp(0, 20));
        final rawCellHeight = availableHeight / rowCount;
        // Pastikan tinggi tombol minimal 64dp dan 4 baris (16 tombol) muat utuh.
        final cellHeight = rawCellHeight >= AppSpacing.buttonMinHeight
            ? rawCellHeight.clamp(AppSpacing.buttonMinHeight, 132.0)
            : AppSpacing.buttonMinHeight;

        return GridView.builder(
          physics: rawCellHeight >= AppSpacing.buttonMinHeight
              ? const NeverScrollableScrollPhysics()
              : const AlwaysScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            mainAxisExtent: cellHeight,
          ),
          itemCount: buttons.length,
          itemBuilder: (context, index) {
            final button = buttons[index];
            final isActivePhase = activeTwoTap?.buttonKey == button.key;
            final phaseDurationMs = isActivePhase
                ? (currentClockMs - activeTwoTap!.startClockMs)
                    .clamp(0, 3600000)
                : 0;

            return TactileTagButton(
              label: button.label,
              accentColor: button.accentColor,
              softTintColor: button.softTintColor,
              shadowColor: button.shadowColor,
              isActive: isActivePhase,
              reserveHeaderSpace: true,
              headerTrailing: isActivePhase
                  ? _ActiveRecordingPill(durationMs: phaseDurationMs)
                  : (button.isTwoTap
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: button.softTintColor,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            '2-TAP',
                            style: AppTypography.badgeChipLabel.copyWith(
                              fontSize: 10,
                              color: button.accentColor,
                            ),
                          ),
                        )
                      : null),
              onTap: () => onButtonTap(button),
            );
          },
        );
      },
    );
  }
}

class _ActiveRecordingPill extends StatelessWidget {
  const _ActiveRecordingPill({required this.durationMs});

  final int durationMs;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.foulSoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.foulPrimary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'ACTIVE',
            style: AppTypography.badgeChipLabel.copyWith(
              fontSize: 9,
              color: AppColors.foulLip,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            formatClockMs(durationMs),
            style: AppTypography.badgeChipLabel.copyWith(
              fontSize: 9,
              color: AppColors.foulLip,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventLogPanel extends StatelessWidget {
  const _EventLogPanel({
    required this.eventsAsync,
    required this.onToggleStar,
    required this.onEventTap,
  });

  final AsyncValue<List<MatchEventRecord>> eventsAsync;
  final ValueChanged<MatchEventRecord> onToggleStar;
  final ValueChanged<MatchEventRecord> onEventTap;

  @override
  Widget build(BuildContext context) {
    final eventCount = eventsAsync.valueOrNull?.length ?? 0;

    return TactileSurface(
      borderRadius: AppRadius.panel,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Event Log',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.screenTitle.copyWith(fontSize: 18),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgHeader,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '$eventCount',
                  style: AppTypography.badgeChipLabel.copyWith(
                    color: AppColors.bgSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: eventsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: Text(
                  'Failed to load event log.',
                  style: AppTypography.bodyEventLog.copyWith(
                    color: AppColors.foulPrimary,
                  ),
                ),
              ),
              data: (events) {
                if (events.isEmpty) {
                  return Center(
                    child: Text(
                      'No events tagged yet — tap a button to record.',
                      style: AppTypography.bodyEventLog.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: events.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final event = events[index];
                    final isHome = event.team == ActiveTeam.home.dbValue;
                    final buttonDef = ButtonBank.findByKey(event.buttonKey);
                    final accentColor = buttonDef?.accentColor ??
                        (isHome
                            ? AppColors.homeToggle
                            : AppColors.opponentToggle);

                    return Material(
                      color: AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: InkWell(
                        onTap: () => onEventTap(event),
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(AppRadius.control),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppRadius.control - 1),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: accentColor,
                                    width: 3.5,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              formatClockMs(event.clockMs),
                                              style: AppTypography
                                                  .badgeChipLabel
                                                  .copyWith(
                                                fontSize: 11,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              isHome ? 'HOME' : 'OPPONENT',
                                              style: AppTypography
                                                  .badgeChipLabel
                                                  .copyWith(
                                                fontSize: 10,
                                                color: isHome
                                                    ? AppColors.primaryLip
                                                    : AppColors.foulLip,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          event.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.bodyEventLog
                                              .copyWith(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => onToggleStar(event),
                                    tooltip: 'Highlight',
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 28,
                                      minHeight: 28,
                                    ),
                                    icon: Icon(
                                      event.isStarred
                                          ? Icons.star
                                          : Icons.star_border,
                                      size: 19,
                                      color: event.isStarred
                                          ? AppColors.starHighlight
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.play_circle_outline,
                                    size: 18,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
