import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/logic/halftime_insight.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tactical_background.dart';
import '../../../core/theme/tactile_surface.dart';
import '../../player/presentation/clip_player_screen.dart';
import '../../tagger/application/match_clock_provider.dart';
import '../../tagger/application/tagger_provider.dart';
import '../application/halftime_review_provider.dart';
import 'manual_court_map.dart';

enum _CourtPinFilter {
  all('All'),
  goals('Goals'),
  shots('Shots'),
  turnovers('Turnovers');

  const _CourtPinFilter(this.label);
  final String label;
}

/// Layar 6: Laporan Jeda Babak 1 Layar Landscape (Statistik, Insight, Court Map, Top 3).
class HalftimeReviewScreen extends ConsumerStatefulWidget {
  const HalftimeReviewScreen({
    super.key,
    required this.matchId,
  });

  final String matchId;

  @override
  ConsumerState<HalftimeReviewScreen> createState() =>
      _HalftimeReviewScreenState();
}

class _HalftimeReviewScreenState extends ConsumerState<HalftimeReviewScreen> {
  _CourtPinFilter _pinFilter = _CourtPinFilter.all;

  static const Set<String> _shotKeys = {
    'goal',
    'shot_saved',
    'shot_blocked',
    'shot_off_target',
    'penalty',
    'ten_meter_penalty',
  };

  void _openClipPlayer(BuildContext context, MatchEventRecord event) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClipPlayerScreen(
          matchId: widget.matchId,
          eventId: event.id,
        ),
      ),
    );
  }

  Future<void> _openStatClips(
    BuildContext context,
    String title,
    List<MatchEventRecord> events,
  ) async {
    if (events.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No $title clips recorded in this filter.')),
      );
      return;
    }

    if (events.length == 1) {
      _openClipPlayer(context, events.first);
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$title (${events.length})'),
        content: SizedBox(
          width: 420,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: events.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (_, index) {
              final evt = events[index];
              return ListTile(
                dense: true,
                leading: const Icon(
                  Icons.play_circle_fill,
                  color: AppColors.attackPrimary,
                ),
                title: Text(
                  '${formatClockMs(evt.clockMs)} · ${evt.label}',
                  style: AppTypography.bodyEventLog,
                ),
                subtitle: Text('Half ${evt.half}'),
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  _openClipPlayer(context, evt);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  List<MatchEventRecord> _filterCourtEvents(List<MatchEventRecord> events) {
    switch (_pinFilter) {
      case _CourtPinFilter.all:
        return events;
      case _CourtPinFilter.goals:
        return events.where((e) => e.buttonKey == 'goal').toList();
      case _CourtPinFilter.shots:
        return events.where((e) => _shotKeys.contains(e.buttonKey)).toList();
      case _CourtPinFilter.turnovers:
        return events.where((e) => e.buttonKey == 'turnover').toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchAsync = ref.watch(matchByIdStreamProvider(widget.matchId));
    final eventsAsync = ref.watch(matchEventsStreamProvider(widget.matchId));
    final uiState = ref.watch(halftimeReviewProvider(widget.matchId));
    final uiNotifier = ref.read(halftimeReviewProvider(widget.matchId).notifier);
    final matchValue = matchAsync.valueOrNull;

    return Scaffold(
      body: TacticalGridBackground(
        child: Column(
          children: [
            _HalftimeHudHeader(
              match: matchValue,
              selectedFilter: uiState.halfFilter,
              isAttachingVideo: uiState.isAttachingVideo,
              onBackTap: () => Navigator.of(context).pop(),
              onFilterChanged: (filter) {
                HapticFeedback.selectionClick();
                uiNotifier.setHalfFilter(filter);
              },
              onSyncVideoTap: matchValue == null
                  ? null
                  : () async {
                      final hasVideo = matchValue.videoUri != null &&
                          matchValue.videoUri!.isNotEmpty;
                      if (!hasVideo) {
                        final name = await uiNotifier.attachLocalMp4();
                        if (name != null && context.mounted) {
                          HapticFeedback.lightImpact();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Video linked: $name')),
                          );
                        }
                      } else {
                        final events = eventsAsync.valueOrNull ?? [];
                        if (events.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Tag at least 1 event to open Clip Player and sync Kick-off.',
                              ),
                            ),
                          );
                          return;
                        }
                        _openClipPlayer(context, events.first);
                      }
                    },
            ),
            Expanded(
              child: matchAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: OutlinedButton(
                    onPressed: () =>
                        ref.invalidate(matchByIdStreamProvider(widget.matchId)),
                    child: const Text('Retry Loading Match'),
                  ),
                ),
                data: (match) {
                  if (match == null) {
                    return const Center(child: Text('Match not found.'));
                  }

                  return eventsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) => Center(
                      child: OutlinedButton(
                        onPressed: () => ref.invalidate(
                          matchEventsStreamProvider(widget.matchId),
                        ),
                        child: const Text('Retry Loading Events'),
                      ),
                    ),
                    data: (allEvents) {
                      final filteredEvents = uiState.halfFilter.halfValue ==
                              null
                          ? allEvents
                          : allEvents
                              .where(
                                (e) => e.half == uiState.halfFilter.halfValue,
                              )
                              .toList();

                      final stats = HalftimeInsightEngine.buildStatSummaries(
                        filteredEvents,
                      );
                      final insights = HalftimeInsightEngine.generateInsights(
                        filteredEvents,
                        homeName: match.homeName,
                        opponentName: match.opponentName,
                      );
                      final top3 = HalftimeInsightEngine.selectTop3Highlights(
                        filteredEvents,
                      );
                      final courtEvents = _filterCourtEvents(filteredEvents);

                      // Pilih event default untuk ditaruh di Manual Court Map.
                      final pinTargetId = uiState.selectedEventIdForPin ??
                          (filteredEvents.isNotEmpty
                              ? filteredEvents.first.id
                              : null);

                      final isShortScreen =
                          MediaQuery.sizeOf(context).height < 600;
                      final outerPadding =
                          isShortScreen ? 12.0 : AppSpacing.screenMargin;

                      final statsAndInsightZone = _StatScoreboardPanel(
                        match: match,
                        stats: stats,
                        insights: insights,
                        onStatTap: (title, evts) =>
                            _openStatClips(context, title, evts),
                      );

                      final courtMapZone = _ManualCourtMapPanel(
                        match: match,
                        filteredEvents: filteredEvents,
                        courtEvents: courtEvents,
                        pinTargetId: pinTargetId,
                        selectedPinFilter: _pinFilter,
                        onPinFilterChanged: (f) {
                          HapticFeedback.selectionClick();
                          setState(() => _pinFilter = f);
                        },
                        onSelectPinEvent: uiNotifier.selectEventForPin,
                        onCourtTap: (x, y) async {
                          if (pinTargetId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'No events available to pin on the court.',
                                ),
                              ),
                            );
                            return;
                          }
                          await uiNotifier.placeCourtPin(
                            eventId: pinTargetId,
                            courtX: x,
                            courtY: y,
                          );
                          if (!context.mounted) return;
                          HapticFeedback.lightImpact();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Court pin saved.'),
                              duration: Duration(milliseconds: 1200),
                            ),
                          );
                        },
                        onPinTap: (event) => _openClipPlayer(context, event),
                      );

                      return Padding(
                        padding: EdgeInsets.all(outerPadding),
                        child: Column(
                          children: [
                            if (uiState.errorMessage != null) ...[
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.foulSoft,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.control),
                                  border:
                                      Border.all(color: AppColors.foulPrimary),
                                ),
                                child: Text(
                                  uiState.errorMessage!,
                                  style: AppTypography.bodyEventLog.copyWith(
                                    color: AppColors.foulPrimary,
                                  ),
                                ),
                              ),
                            ],
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Kolom Kiri (flex: 3): Stats + Insight & Court Map
                                  Expanded(
                                    flex: 3,
                                    child: isShortScreen
                                        ? SingleChildScrollView(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                statsAndInsightZone,
                                                const SizedBox(
                                                  height: AppSpacing.gap,
                                                ),
                                                SizedBox(
                                                  height: 290,
                                                  child: courtMapZone,
                                                ),
                                              ],
                                            ),
                                          )
                                        : Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              statsAndInsightZone,
                                              const SizedBox(
                                                height: AppSpacing.gap,
                                              ),
                                              Expanded(child: courtMapZone),
                                            ],
                                          ),
                                  ),
                                  SizedBox(width: outerPadding),
                                  // Kolom Kanan (flex: 2): Top 3 Highlight Clips
                                  Expanded(
                                    flex: 2,
                                    child: _TopHighlightsPanel(
                                      top3: top3,
                                      homeName: match.homeName,
                                      opponentName: match.opponentName,
                                      onClipTap: (event) =>
                                          _openClipPlayer(context, event),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HalftimeHudHeader extends StatelessWidget {
  const _HalftimeHudHeader({
    required this.match,
    required this.selectedFilter,
    required this.isAttachingVideo,
    required this.onBackTap,
    required this.onFilterChanged,
    required this.onSyncVideoTap,
  });

  final MatchRecord? match;
  final HalfFilter selectedFilter;
  final bool isAttachingVideo;
  final VoidCallback onBackTap;
  final ValueChanged<HalfFilter> onFilterChanged;
  final VoidCallback? onSyncVideoTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 1000;
    final hasVideo =
        match?.videoUri != null && match!.videoUri!.isNotEmpty;
    final showKickoffPill =
        width >= 1080 && hasVideo && match?.kickoffOffsetMs != null;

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
            TactileSurface(
              onTap: onBackTap,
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
            SizedBox(width: isCompact ? 8 : 12),
            Text(
              'Halftime Review',
              style: AppTypography.screenTitle.copyWith(
                color: AppColors.bgSurface,
                fontWeight: FontWeight.w700,
                fontSize: isCompact ? 17 : 20,
              ),
            ),
            if (match != null) ...[
              SizedBox(width: isCompact ? 8 : 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.hudSurface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.hudBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            match!.homeName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.badgeChipLabel.copyWith(
                              fontSize: 12,
                              color: AppColors.homeToggle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${match!.homeScore} - ${match!.opponentScore}',
                          style: AppTypography.matchClock.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            match!.opponentName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.badgeChipLabel.copyWith(
                              fontSize: 12,
                              color: AppColors.opponentToggle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ] else
              const Spacer(),
            if (showKickoffPill) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.restartSoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.restartPrimary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Kick-off ${formatClockMs(match!.kickoffOffsetMs)}',
                      style: AppTypography.badgeChipLabel.copyWith(
                        fontSize: 11,
                        color: AppColors.restartPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(width: isCompact ? 6 : 10),
            Flexible(
              flex: 0,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Segmen Filter Babak di atas track gelap AppColors.hudSurface
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: AppColors.hudSurface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.hudBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final filter in HalfFilter.values)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              child: TactileSurface(
                                onTap: () => onFilterChanged(filter),
                                borderRadius: AppRadius.pill,
                                backgroundColor: selectedFilter == filter
                                    ? AppColors.attackPrimary
                                    : Colors.transparent,
                                borderColor: selectedFilter == filter
                                    ? AppColors.attackPrimary
                                    : Colors.transparent,
                                bevelColor: selectedFilter == filter
                                    ? AppColors.primaryLip
                                    : Colors.transparent,
                                borderWidth: 0,
                                bevelHeight:
                                    selectedFilter == filter ? 2.0 : 0.0,
                                enableHaptics: false,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: Text(
                                  filter.label,
                                  style: AppTypography.badgeChipLabel.copyWith(
                                    fontSize: 11,
                                    fontWeight: selectedFilter == filter
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: selectedFilter == filter
                                        ? AppColors.bgSurface
                                        : AppColors.hudSubText,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (match != null) ...[
                      SizedBox(width: isCompact ? 6 : 10),
                      TactileSurface(
                        onTap: isAttachingVideo ? null : onSyncVideoTap,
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
                            Icon(
                              hasVideo ? Icons.sync : Icons.video_settings,
                              size: 17,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              hasVideo ? 'Sync Video' : 'Attach Video',
                              style: AppTypography.badgeChipLabel.copyWith(
                                fontSize: 12,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _StatScoreboardPanel extends StatelessWidget {
  const _StatScoreboardPanel({
    required this.match,
    required this.stats,
    required this.insights,
    required this.onStatTap,
  });

  final MatchRecord match;
  final List<HalftimeStatSummary> stats;
  final List<String> insights;
  final void Function(String title, List<MatchEventRecord> events) onStatTap;

  @override
  Widget build(BuildContext context) {
    return TactileSurface(
      borderRadius: AppRadius.panel,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.scoreboard_outlined,
                size: 19,
                color: AppColors.attackPrimary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${match.homeName} vs ${match.opponentName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.screenTitle.copyWith(fontSize: 17),
                ),
              ),
              const SizedBox(width: 8),
              _LegendDot(
                color: AppColors.homeToggle,
                label: match.homeName,
              ),
              const SizedBox(width: 10),
              _LegendDot(
                color: AppColors.opponentToggle,
                label: match.opponentName,
              ),
              const SizedBox(width: 10),
              Text(
                'Tap any stat to play clips',
                style: AppTypography.badgeChipLabel.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (int i = 0; i < stats.length; i++) ...[
                Expanded(
                  child: _StatComparisonCard(
                    stat: stats[i],
                    onTapHome: () => onStatTap(
                      '${match.homeName} ${stats[i].label}',
                      stats[i].homeEvents,
                    ),
                    onTapOpponent: () => onStatTap(
                      '${match.opponentName} ${stats[i].label}',
                      stats[i].opponentEvents,
                    ),
                  ),
                ),
                if (i != stats.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 10),
          // Banner Auto Insight (soft blue tint + strip aksen kiri 4dp biru)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.attackSoft.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(AppRadius.button),
              border: Border.all(
                color: AppColors.attackPrimary.withValues(alpha: 0.25),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.button - 1),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: AppColors.attackPrimary,
                      width: AppSpacing.leftAccentWidth,
                    ),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.attackPrimary,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                      ),
                      child: const Icon(
                        Icons.bolt,
                        color: AppColors.bgSurface,
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: AppTypography.bodyEventLog.copyWith(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Auto Insight: ',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.attackPrimary,
                              ),
                            ),
                            TextSpan(text: insights.join(' ')),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 90),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.badgeChipLabel.copyWith(fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _StatComparisonCard extends StatelessWidget {
  const _StatComparisonCard({
    required this.stat,
    required this.onTapHome,
    required this.onTapOpponent,
  });

  final HalftimeStatSummary stat;
  final VoidCallback onTapHome;
  final VoidCallback onTapOpponent;

  @override
  Widget build(BuildContext context) {
    final showFoulWarning = stat.key == 'fouls' &&
        (stat.homeCount >= 5 || stat.opponentCount >= 5);

    return TactileSurface(
      borderRadius: AppRadius.button,
      backgroundColor: AppColors.subSurface,
      borderColor: AppColors.borderSubtle,
      bevelColor: stat.accentColor.withValues(alpha: 0.45),
      borderWidth: 1.2,
      bevelHeight: 3.0,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: stat.accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  stat.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.badgeChipLabel.copyWith(
                    fontSize: 11,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (showFoulWarning) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.foulSoft,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Text(
                    '10m',
                    style: AppTypography.badgeChipLabel.copyWith(
                      fontSize: 9,
                      color: AppColors.foulPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TactileSurface(
                  onTap: onTapHome,
                  borderRadius: AppRadius.control,
                  backgroundColor: AppColors.bgSurface,
                  borderColor: AppColors.borderSubtle,
                  bevelColor: AppColors.homeToggle,
                  borderWidth: 1,
                  bevelHeight: 2.5,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Center(
                    child: Text(
                      '${stat.homeCount}',
                      style: AppTypography.statCardNumber.copyWith(
                        fontSize: 22,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: TactileSurface(
                  onTap: onTapOpponent,
                  borderRadius: AppRadius.control,
                  backgroundColor:
                      (stat.key == 'fouls' && stat.opponentCount >= 5)
                          ? AppColors.foulSoft
                          : AppColors.bgSurface,
                  borderColor: (stat.key == 'fouls' && stat.opponentCount >= 5)
                      ? AppColors.foulPrimary
                      : AppColors.borderSubtle,
                  bevelColor: (stat.key == 'fouls' && stat.opponentCount >= 5)
                      ? AppColors.foulPrimary
                      : AppColors.opponentToggle,
                  borderWidth: 1,
                  bevelHeight: 2.5,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Center(
                    child: Text(
                      '${stat.opponentCount}',
                      style: AppTypography.statCardNumber.copyWith(
                        fontSize: 22,
                        color: (stat.key == 'fouls' && stat.opponentCount >= 5)
                            ? AppColors.foulPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ManualCourtMapPanel extends StatelessWidget {
  const _ManualCourtMapPanel({
    required this.match,
    required this.filteredEvents,
    required this.courtEvents,
    required this.pinTargetId,
    required this.selectedPinFilter,
    required this.onPinFilterChanged,
    required this.onSelectPinEvent,
    required this.onCourtTap,
    required this.onPinTap,
  });

  final MatchRecord match;
  final List<MatchEventRecord> filteredEvents;
  final List<MatchEventRecord> courtEvents;
  final String? pinTargetId;
  final _CourtPinFilter selectedPinFilter;
  final ValueChanged<_CourtPinFilter> onPinFilterChanged;
  final ValueChanged<String?> onSelectPinEvent;
  final void Function(double x, double y) onCourtTap;
  final ValueChanged<MatchEventRecord> onPinTap;

  @override
  Widget build(BuildContext context) {
    return TactileSurface(
      borderRadius: AppRadius.panel,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.stadium_outlined,
                size: 19,
                color: AppColors.restartPrimary,
              ),
              const SizedBox(width: 6),
              Text(
                'Manual Court Map',
                style: AppTypography.screenTitle.copyWith(fontSize: 17),
              ),
              const SizedBox(width: AppSpacing.gap),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final filter in _CourtPinFilter.values) ...[
                          TactileSurface(
                            onTap: () => onPinFilterChanged(filter),
                            borderRadius: AppRadius.pill,
                            backgroundColor: selectedPinFilter == filter
                                ? AppColors.bgHeader
                                : AppColors.subSurface,
                            borderColor: selectedPinFilter == filter
                                ? AppColors.bgHeader
                                : AppColors.borderSubtle,
                            bevelColor: AppColors.cardBevel,
                            borderWidth: 1,
                            bevelHeight:
                                selectedPinFilter == filter ? 1.5 : 2.0,
                            enableHaptics: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            child: Text(
                              filter.label,
                              style: AppTypography.badgeChipLabel.copyWith(
                                fontSize: 11,
                                color: selectedPinFilter == filter
                                    ? AppColors.bgSurface
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          if (filter != _CourtPinFilter.values.last)
                            const SizedBox(width: 5),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Dropdown pemilih event untuk menaruh pin secara manual di lapangan
          Row(
            children: [
              if (filteredEvents.isNotEmpty)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.subSurface,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isDense: true,
                        isExpanded: true,
                        value: pinTargetId,
                        items: [
                          for (final evt in filteredEvents)
                            DropdownMenuItem(
                              value: evt.id,
                              child: Text(
                                'Place pin: ${formatClockMs(evt.clockMs)} · ${evt.label}',
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.badgeChipLabel,
                              ),
                            ),
                        ],
                        onChanged: onSelectPinEvent,
                      ),
                    ),
                  ),
                )
              else
                Text(
                  'Tag events to place court pins.',
                  style: AppTypography.badgeChipLabel,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ManualCourtMap(
              events: courtEvents,
              directionLabel: '${match.homeName} Attacking',
              onCourtTap: onCourtTap,
              onPinTap: onPinTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopHighlightsPanel extends StatelessWidget {
  const _TopHighlightsPanel({
    required this.top3,
    required this.homeName,
    required this.opponentName,
    required this.onClipTap,
  });

  final List<MatchEventRecord> top3;
  final String homeName;
  final String opponentName;
  final ValueChanged<MatchEventRecord> onClipTap;

  @override
  Widget build(BuildContext context) {
    return TactileSurface(
      borderRadius: AppRadius.panel,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.star,
                size: 20,
                color: AppColors.starHighlight,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Top 3 Highlight Clips',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.screenTitle.copyWith(fontSize: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '1-tap instant replay for team talk',
            style: AppTypography.badgeChipLabel,
          ),
          const SizedBox(height: AppSpacing.gap),
          Expanded(
            child: top3.isEmpty
                ? Center(
                    child: Text(
                      'No highlight clips yet — tag events in Live Tagger first.',
                      style: AppTypography.bodyEventLog.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.separated(
                    itemCount: top3.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.gap),
                    itemBuilder: (context, index) {
                      final event = top3[index];
                      return _HighlightClipCard(
                        rank: index + 1,
                        event: event,
                        homeName: homeName,
                        opponentName: opponentName,
                        onTap: () => onClipTap(event),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            'Priority: Starred → Goals → Turnovers → Chances',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.badgeChipLabel.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _HighlightClipCard extends StatelessWidget {
  const _HighlightClipCard({
    required this.rank,
    required this.event,
    required this.homeName,
    required this.opponentName,
    required this.onTap,
  });

  final int rank;
  final MatchEventRecord event;
  final String homeName;
  final String opponentName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isHome = event.team == 'home';
    final teamName = isHome ? homeName : opponentName;
    final accentColor = HalftimeInsightEngine.colorForEvent(event);

    return TactileSurface(
      onTap: onTap,
      borderRadius: AppRadius.button,
      backgroundColor: AppColors.subSurface,
      borderColor: AppColors.borderSubtle,
      bevelColor: AppColors.cardBevel,
      leftAccentColor: accentColor,
      leftAccentWidth: AppSpacing.leftAccentWidth,
      bevelHeight: AppSpacing.tactileBottomBorder,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            alignment: Alignment.center,
            child: Text(
              '#$rank',
              style: AppTypography.tagButtonLabel.copyWith(
                color: accentColor == AppColors.goalPrimary
                    ? AppColors.textPrimary
                    : AppColors.bgSurface,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.tagButtonLabel,
                      ),
                    ),
                    if (event.isStarred)
                      const Icon(
                        Icons.star,
                        size: 18,
                        color: AppColors.starHighlight,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatClockMs(event.clockMs),
                      style: AppTypography.badgeChipLabel.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isHome
                            ? AppColors.homeToggle
                            : AppColors.opponentToggle,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        teamName,
                        style: AppTypography.badgeChipLabel.copyWith(
                          fontSize: 10,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Text(
                        'Half ${event.half}',
                        style: AppTypography.badgeChipLabel.copyWith(
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TactileSurface(
            onTap: onTap,
            borderRadius: AppRadius.pill,
            backgroundColor: AppColors.attackPrimary,
            borderColor: AppColors.attackPrimary,
            bevelColor: AppColors.primaryLip,
            borderWidth: 1,
            bevelHeight: 2.5,
            padding: const EdgeInsets.all(8),
            child: const Icon(
              Icons.play_arrow,
              color: AppColors.bgSurface,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
