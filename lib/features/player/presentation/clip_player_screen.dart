import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../../core/config/button_bank.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/logic/clip_math.dart';
import '../../../core/platform/local_video_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tactile_surface.dart';
import '../../matches/application/match_setup_provider.dart';
import '../../tagger/application/match_clock_provider.dart';
import '../../tagger/application/tagger_provider.dart';
import '../application/telestration_provider.dart';
import 'telestration_overlay.dart';

/// Stream event tunggal berdasarkan eventId.
final eventByIdStreamProvider =
    StreamProvider.autoDispose.family<MatchEventRecord?, String>((ref, eventId) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.matchEvents)..where((t) => t.id.equals(eventId)))
      .watchSingleOrNull();
});

/// Layar 5: Pemutar Klip Virtual Instan & Kanvas Coret Video (Telestration).
class ClipPlayerScreen extends ConsumerStatefulWidget {
  const ClipPlayerScreen({
    super.key,
    required this.matchId,
    required this.eventId,
  });

  final String matchId;
  final String eventId;

  @override
  ConsumerState<ClipPlayerScreen> createState() => _ClipPlayerScreenState();
}

class _ClipPlayerScreenState extends ConsumerState<ClipPlayerScreen> {
  VideoPlayerController? _controller;
  String? _loadedVideoUri;
  bool _isInitializingVideo = false;
  String? _videoError;
  bool _isPickingVideo = false;
  int _clipStartMs = 0;
  int _clipEndMs = 0;
  bool _hasAutoPausedForClip = false;

  @override
  void dispose() {
    _controller?.removeListener(_onVideoTick);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initVideo(MatchRecord match, MatchEventRecord event) async {
    final uri = match.videoUri;
    if (uri == null || uri.isEmpty) return;
    if (_loadedVideoUri == uri && _controller != null && _videoError == null) {
      return;
    }

    setState(() {
      _isInitializingVideo = true;
      _videoError = null;
      _loadedVideoUri = uri;
    });

    _controller?.removeListener(_onVideoTick);
    await _controller?.dispose();
    _controller = null;

    try {
      // Periksa ulang izin URI content:// atau keberadaan file lokal sebelum memutar.
      final accessible = await LocalVideoPicker.canAccessUri(uri);
      if (!accessible) {
        if (!mounted) return;
        setState(() {
          _isInitializingVideo = false;
          _videoError =
              'Local video access lost or file was moved/deleted. Please pick the MP4 again.';
        });
        return;
      }

      final controller = LocalVideoPicker.createController(uri);
      await controller.initialize();

      final def = ButtonBank.findByKey(event.buttonKey);
      final videoDurationMs = controller.value.duration.inMilliseconds;
      final range = ClipMath.computeClipRange(
        clockMs: event.clockMs,
        kickoffOffsetMs: match.kickoffOffsetMs,
        leadMs: def?.leadMs ?? ClipMath.defaultLeadMs,
        lagMs: def?.lagMs ?? ClipMath.defaultLagMs,
        videoDurationMs: videoDurationMs > 0 ? videoDurationMs : null,
      );

      final startMs = event.clipStartMs ?? range.clipStartMs;
      final endMs = event.clipEndMs ?? range.clipEndMs;
      _hasAutoPausedForClip = false;

      await controller.seekTo(Duration(milliseconds: startMs));
      await controller.play();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      controller.addListener(_onVideoTick);
      setState(() {
        _controller = controller;
        _clipStartMs = startMs;
        _clipEndMs = endMs;
        _isInitializingVideo = false;
        _videoError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isInitializingVideo = false;
        _videoError =
            'Unable to open this video. Please check file format (.mp4) or storage permission.';
      });
    }
  }

  void _onVideoTick() {
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      final posMs = controller.value.position.inMilliseconds;
      // Jeda otomatis satu kali saat mencapai clipEndMs; Play berikutnya tetap lanjut.
      if (ClipMath.shouldAutoPauseAtClipEnd(
        positionMs: posMs,
        clipStartMs: _clipStartMs,
        clipEndMs: _clipEndMs,
        isPlaying: controller.value.isPlaying,
        hasAutoPausedForClip: _hasAutoPausedForClip,
      )) {
        _hasAutoPausedForClip = true;
        controller.pause();
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _attachOrReplaceMp4(
    MatchRecord match,
    MatchEventRecord event,
  ) async {
    setState(() => _isPickingVideo = true);
    final picked = await LocalVideoPicker.pickMp4();

    if (!mounted) return;

    if (picked.wasCancelled) {
      setState(() => _isPickingVideo = false);
      return;
    }

    if (picked.errorMessage != null || picked.file == null) {
      setState(() {
        _isPickingVideo = false;
        _videoError = picked.errorMessage ?? 'Failed to pick local .mp4 file.';
      });
      return;
    }

    await ref.read(matchRepositoryProvider).attachVideoUri(
          matchId: match.id,
          videoUri: picked.file!.uri,
        );

    if (!mounted) return;
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Video linked: ${picked.file!.name}')),
    );
    _loadedVideoUri = null;
    setState(() {
      _isPickingVideo = false;
      _videoError = null;
    });
  }

  Future<void> _seekToMs(int targetMs) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final maxMs = controller.value.duration.inMilliseconds;
    final clamped = targetMs.clamp(0, maxMs);
    await controller.seekTo(Duration(milliseconds: clamped));
  }

  Future<void> _seekRelative(int deltaMs) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final current = controller.value.position.inMilliseconds;
    await _seekToMs(current + deltaMs);
  }

  Future<void> _replayClip() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    _hasAutoPausedForClip = false;
    await controller.seekTo(Duration(milliseconds: _clipStartMs));
    await controller.play();
  }

  Future<void> _syncKickoffAtCurrentPosition(MatchRecord match) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final posMs = controller.value.position.inMilliseconds;
    final offsetMs = ClipMath.computeKickoffOffset(videoPositionMs: posMs);

    await ref.read(matchRepositoryProvider).syncKickoffOffset(
          matchId: match.id,
          kickoffOffsetMs: offsetMs,
          videoDurationMs: controller.value.duration.inMilliseconds,
        );

    if (!mounted) return;
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Kick-off synced at ${formatClockMs(posMs)}. All clips updated.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matchAsync = ref.watch(matchByIdStreamProvider(widget.matchId));
    final eventAsync = ref.watch(eventByIdStreamProvider(widget.eventId));
    final telestrationState = ref.watch(telestrationProvider(widget.eventId));
    final telestrationNotifier =
        ref.read(telestrationProvider(widget.eventId).notifier);
    final isWide = MediaQuery.sizeOf(context).width >= 1024;
    final isCompact = MediaQuery.sizeOf(context).width < 1000;

    return Scaffold(
      backgroundColor: AppColors.bgHeader,
      body: matchAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Text(
            'Unable to load match.',
            style: TextStyle(color: AppColors.bgSurface),
          ),
        ),
        data: (match) => eventAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(
            child: Text(
              'Unable to load event.',
              style: TextStyle(color: AppColors.bgSurface),
            ),
          ),
          data: (event) {
            if (match == null || event == null) {
              return Center(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back'),
                ),
              );
            }

            final hasVideo =
                match.videoUri != null && match.videoUri!.isNotEmpty;
            if (hasVideo &&
                _loadedVideoUri != match.videoUri &&
                !_isInitializingVideo &&
                _videoError == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _initVideo(match, event);
                }
              });
            }

            final isVideoReady =
                _controller != null && _controller!.value.isInitialized;
            final currentVideoMs =
                isVideoReady ? _controller!.value.position.inMilliseconds : 0;
            final videoDurationMs =
                isVideoReady ? _controller!.value.duration.inMilliseconds : 0;
            final isPlaying = isVideoReady && _controller!.value.isPlaying;

            final activeStartMs = event.clipStartMs ?? _clipStartMs;
            final activeEndMs = event.clipEndMs ?? _clipEndMs;
            final isHome = event.team == ActiveTeam.home.dbValue;
            final categoryColor =
                ButtonBank.findByKey(event.buttonKey)?.accentColor ??
                    AppColors.goalPrimary;

            return SafeArea(
              child: Stack(
                children: [
                  // Area Utama Video + Telestration Canvas (terkunci 1:1 ke rasio video)
                  Positioned.fill(
                    child: Center(
                      child: !hasVideo
                          ? _NoVideoPlaceholder(
                              isPicking: _isPickingVideo,
                              onPickMp4: () =>
                                  _attachOrReplaceMp4(match, event),
                            )
                          : _isInitializingVideo
                              ? const Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                      color: AppColors.bgSurface,
                                    ),
                                    SizedBox(height: AppSpacing.gap),
                                    Text(
                                      'Loading local video...',
                                      style: TextStyle(
                                        color: AppColors.bgSurface,
                                      ),
                                    ),
                                  ],
                                )
                              : _videoError != null
                                  ? _VideoErrorPlaceholder(
                                      message: _videoError!,
                                      onRetry: () {
                                        _loadedVideoUri = null;
                                        _initVideo(match, event);
                                      },
                                      onPickAnother: () =>
                                          _attachOrReplaceMp4(match, event),
                                    )
                                  : isVideoReady
                                      ? AspectRatio(
                                          aspectRatio:
                                              _controller!.value.aspectRatio,
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              VideoPlayer(_controller!),
                                              TelestrationOverlay(
                                                state: telestrationState,
                                                currentVideoMs: currentVideoMs,
                                                onStrokeStart:
                                                    (point, videoMs) =>
                                                        telestrationNotifier
                                                            .startStroke(
                                                  point,
                                                  videoMs: videoMs,
                                                ),
                                                onStrokeUpdate:
                                                    telestrationNotifier
                                                        .updateStroke,
                                                onStrokeEnd: () {
                                                  telestrationNotifier
                                                      .endStroke();
                                                },
                                              ),
                                            ],
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                    ),
                  ),

                  // Top Floating HUD Bar + Pill Status Paused
                  Positioned(
                    top: 10,
                    left: 12,
                    right: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _TopFloatingHudBar(
                          event: event,
                          categoryColor: categoryColor,
                          isHome: isHome,
                          isVideoReady: isVideoReady,
                          currentVideoMs: currentVideoMs,
                          videoDurationMs: videoDurationMs,
                          isCompact: isCompact,
                          onBackTap: () => Navigator.of(context).pop(),
                          onSyncKickoffTap: () =>
                              _syncKickoffAtCurrentPosition(match),
                          onToggleStarTap: () {
                            HapticFeedback.selectionClick();
                            ref
                                .read(
                                  eventControllerProvider(widget.matchId)
                                      .notifier,
                                )
                                .toggleStar(event);
                          },
                        ),
                        if (isVideoReady && !isPlaying) ...[
                          const SizedBox(height: 8),
                          IgnorePointer(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.bgHeader.withValues(alpha: 0.85),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                                border: Border.all(color: AppColors.hudBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: AppColors.telestrationYellow,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Paused · Drawing Active',
                                    style:
                                        AppTypography.badgeChipLabel.copyWith(
                                      fontSize: 11,
                                      color: AppColors.hudSubText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Bottom Floating HUD Cluster (Virtual Clip Scrubber + 3-Group Toolbar)
                  Positioned(
                    bottom: 12,
                    left: 12,
                    right: 12,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isVideoReady && videoDurationMs > 0) ...[
                          _VirtualClipScrubber(
                            currentMs: currentVideoMs,
                            durationMs: videoDurationMs,
                            clipStartMs: activeStartMs,
                            clipEndMs: activeEndMs,
                            onSeekMs: _seekToMs,
                          ),
                          const SizedBox(height: 8),
                        ],
                        Center(
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  AppColors.bgHeader.withValues(alpha: 0.90),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.panel),
                              border: Border.all(
                                color: AppColors.hudBorder,
                                width: 1.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppRadius.panel - 1.5,
                              ),
                              child: Container(
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: AppColors.bgHeader,
                                      width: AppSpacing.tactileBottomBorder,
                                    ),
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Grup 1: Playback
                                      if (isVideoReady) ...[
                                        _SeekPillButton(
                                          label: '-5s',
                                          onTap: () => _seekRelative(-5000),
                                        ),
                                        const SizedBox(width: 6),
                                        TactileSurface(
                                          onTap: () {
                                            if (isPlaying) {
                                              _controller!.pause();
                                            } else {
                                              _controller!.play();
                                            }
                                          },
                                          borderRadius: AppRadius.pill,
                                          backgroundColor:
                                              AppColors.attackPrimary,
                                          borderColor: AppColors.attackPrimary,
                                          bevelColor: AppColors.primaryLip,
                                          borderWidth: 1,
                                          bevelHeight: 3.0,
                                          padding: const EdgeInsets.all(8),
                                          child: Icon(
                                            isPlaying
                                                ? Icons.pause
                                                : Icons.play_arrow,
                                            color: AppColors.bgSurface,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        _SeekPillButton(
                                          label: '+5s',
                                          onTap: () => _seekRelative(5000),
                                        ),
                                        const SizedBox(width: 6),
                                        Tooltip(
                                          message: 'Replay Clip',
                                          child: TactileSurface(
                                            onTap: _replayClip,
                                            borderRadius: AppRadius.button,
                                            backgroundColor:
                                                AppColors.hudSurface,
                                            borderColor: AppColors.hudBorder,
                                            bevelColor: AppColors.bgHeader,
                                            borderWidth: 1,
                                            bevelHeight: 2.0,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 7,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.replay,
                                                  size: 17,
                                                  color: AppColors.hudSubText,
                                                ),
                                                if (isWide) ...[
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    'Replay',
                                                    style: AppTypography
                                                        .badgeChipLabel
                                                        .copyWith(
                                                      color:
                                                          AppColors.hudSubText,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ),
                                        const _VerticalDivider(),
                                      ],
                                      // Grup 2: 4 Alat Coret (Freehand, Box, Arrow, Circle)
                                      for (final tool
                                          in TelestrationTool.values) ...[
                                        _ToolPillButton(
                                          tool: tool,
                                          selected:
                                              telestrationState.selectedTool ==
                                                  tool,
                                          showLabel: isWide,
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            telestrationNotifier
                                                .selectTool(tool);
                                          },
                                        ),
                                        if (tool !=
                                            TelestrationTool.values.last)
                                          const SizedBox(width: 5),
                                      ],
                                      const _VerticalDivider(),
                                      // Grup 3: 3 Warna + Stylus/Touch + Undo + Clear
                                      for (final color
                                          in TelestrationColor.values)
                                        _ColorDotButton(
                                          telestrationColor: color,
                                          selected:
                                              telestrationState.selectedColor ==
                                                  color,
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            telestrationNotifier
                                                .selectColor(color);
                                          },
                                        ),
                                      const SizedBox(width: 6),
                                      TactileSurface(
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          telestrationNotifier
                                              .toggleStylusOnly();
                                        },
                                        borderRadius: AppRadius.pill,
                                        backgroundColor:
                                            AppColors.hudSurface,
                                        borderColor:
                                            telestrationState.stylusOnly
                                                ? AppColors.attackPrimary
                                                : AppColors.hudBorder,
                                        bevelColor: AppColors.bgHeader,
                                        borderWidth: 1.5,
                                        bevelHeight: 2.0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              telestrationState.stylusOnly
                                                  ? Icons.draw_outlined
                                                  : Icons.touch_app_outlined,
                                              size: 16,
                                              color: AppColors.homeToggle,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              telestrationState.stylusOnly
                                                  ? 'Stylus'
                                                  : 'Touch',
                                              style: AppTypography
                                                  .badgeChipLabel
                                                  .copyWith(
                                                fontSize: 11,
                                                color: AppColors.bgSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Tooltip(
                                        message: 'Undo Drawing',
                                        child: TactileSurface(
                                          onTap: () {
                                            HapticFeedback.lightImpact();
                                            telestrationNotifier
                                                .undoLastStroke();
                                          },
                                          borderRadius: AppRadius.button,
                                          backgroundColor: AppColors.hudSurface,
                                          borderColor: AppColors.hudBorder,
                                          bevelColor: AppColors.bgHeader,
                                          borderWidth: 1,
                                          bevelHeight: 2.0,
                                          padding: const EdgeInsets.all(8),
                                          child: const Icon(
                                            Icons.undo,
                                            size: 18,
                                            color: AppColors.hudSubText,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Tooltip(
                                        message: 'Clear All Drawings',
                                        child: TactileSurface(
                                          onTap: () {
                                            HapticFeedback.lightImpact();
                                            telestrationNotifier.clearAll();
                                          },
                                          borderRadius: AppRadius.button,
                                          backgroundColor: AppColors.hudSurface,
                                          borderColor: AppColors.foulPrimary
                                              .withValues(alpha: 0.45),
                                          bevelColor: AppColors.bgHeader,
                                          borderWidth: 1,
                                          bevelHeight: 2.0,
                                          padding: const EdgeInsets.all(8),
                                          child: const Icon(
                                            Icons.delete_outline,
                                            size: 18,
                                            color: AppColors.foulSoft,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopFloatingHudBar extends StatelessWidget {
  const _TopFloatingHudBar({
    required this.event,
    required this.categoryColor,
    required this.isHome,
    required this.isVideoReady,
    required this.currentVideoMs,
    required this.videoDurationMs,
    required this.isCompact,
    required this.onBackTap,
    required this.onSyncKickoffTap,
    required this.onToggleStarTap,
  });

  final MatchEventRecord event;
  final Color categoryColor;
  final bool isHome;
  final bool isVideoReady;
  final int currentVideoMs;
  final int videoDurationMs;
  final bool isCompact;
  final VoidCallback onBackTap;
  final VoidCallback onSyncKickoffTap;
  final VoidCallback onToggleStarTap;

  @override
  Widget build(BuildContext context) {
    final halfLabel = event.half == 2 ? '2nd Half' : '1st Half';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 14,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgHeader.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hudBorder, width: 1.5),
      ),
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
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: categoryColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '${event.label} · ${formatClockMs(event.clockMs)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.screenTitle.copyWith(
                      color: AppColors.bgSurface,
                      fontSize: isCompact ? 15 : 17,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isHome
                        ? AppColors.homeToggle
                        : AppColors.opponentToggle,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    isHome ? 'HOME' : 'OPPONENT',
                    style: AppTypography.badgeChipLabel.copyWith(
                      fontSize: 10,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (!isCompact) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.hudSurface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.hudBorder),
                    ),
                    child: Text(
                      halfLabel,
                      style: AppTypography.badgeChipLabel.copyWith(
                        fontSize: 10,
                        color: AppColors.hudSubText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isVideoReady) ...[
            const SizedBox(width: 8),
            Text(
              '${formatClockMs(currentVideoMs)} / ${formatClockMs(videoDurationMs)}',
              style: AppTypography.matchClock.copyWith(
                fontSize: isCompact ? 13 : 15,
                color: AppColors.bgSurface,
              ),
            ),
            SizedBox(width: isCompact ? 6 : 10),
            TactileSurface(
              onTap: onSyncKickoffTap,
              borderRadius: AppRadius.pill,
              backgroundColor: AppColors.hudSurface,
              borderColor: AppColors.hudBorder,
              bevelColor: AppColors.bgHeader,
              borderWidth: 1,
              bevelHeight: 2.0,
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 9 : 12,
                vertical: 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: AppColors.homeToggle,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Sync Kick-off',
                    style: AppTypography.badgeChipLabel.copyWith(
                      fontSize: 12,
                      color: AppColors.bgSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(width: isCompact ? 6 : 8),
          TactileSurface(
            onTap: onToggleStarTap,
            borderRadius: AppRadius.button,
            backgroundColor: event.isStarred
                ? AppColors.goalPrimary
                : AppColors.hudSurface,
            borderColor: event.isStarred
                ? AppColors.goalPrimary
                : AppColors.hudBorder,
            bevelColor:
                event.isStarred ? AppColors.scoringLip : AppColors.bgHeader,
            borderWidth: 1,
            bevelHeight: event.isStarred ? 3.0 : 2.0,
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 9 : 12,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  event.isStarred ? Icons.star : Icons.star_border,
                  size: 17,
                  color: event.isStarred
                      ? AppColors.textPrimary
                      : AppColors.bgSurface,
                ),
                const SizedBox(width: 4),
                Text(
                  'Highlight',
                  style: AppTypography.badgeChipLabel.copyWith(
                    fontSize: 12,
                    color: event.isStarred
                        ? AppColors.textPrimary
                        : AppColors.bgSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VirtualClipScrubber extends StatelessWidget {
  const _VirtualClipScrubber({
    required this.currentMs,
    required this.durationMs,
    required this.clipStartMs,
    required this.clipEndMs,
    required this.onSeekMs,
  });

  final int currentMs;
  final int durationMs;
  final int clipStartMs;
  final int clipEndMs;
  final ValueChanged<int> onSeekMs;

  @override
  Widget build(BuildContext context) {
    final safeDuration = durationMs <= 0 ? 1 : durationMs;
    final clampedStart = clipStartMs.clamp(0, safeDuration);
    final clampedEnd = clipEndMs.clamp(clampedStart, safeDuration);
    final clampedCurrent = currentMs.clamp(0, safeDuration);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1060),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.bgHeader.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.hudBorder),
        ),
        child: Row(
          children: [
            Text(
              formatClockMs(clampedStart),
              style: AppTypography.badgeChipLabel.copyWith(
                fontSize: 11,
                color: AppColors.goalPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final startFrac = clampedStart / safeDuration;
                  final endFrac = clampedEnd / safeDuration;
                  final currentFrac = clampedCurrent / safeDuration;

                  final highlightLeft = startFrac * width;
                  final highlightWidth =
                      ((endFrac - startFrac) * width).clamp(6.0, width);
                  final knobLeft =
                      (currentFrac * width - 8).clamp(0.0, (width - 16).clamp(0.0, width));

                  void seekAt(double dx) {
                    if (width <= 0) return;
                    final frac = (dx / width).clamp(0.0, 1.0);
                    onSeekMs((frac * safeDuration).round());
                  }

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => seekAt(d.localPosition.dx),
                    onHorizontalDragUpdate: (d) => seekAt(d.localPosition.dx),
                    child: SizedBox(
                      height: 20,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppColors.hudSurface,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                          ),
                          Positioned(
                            left: highlightLeft,
                            child: Container(
                              width: highlightWidth,
                              height: 6,
                              decoration: BoxDecoration(
                                color: AppColors.goalPrimary,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                              ),
                            ),
                          ),
                          Positioned(
                            left: knobLeft,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppColors.bgSurface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.attackPrimary,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: const BoxDecoration(
                                    color: AppColors.attackPrimary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Text(
              formatClockMs(clampedEnd),
              style: AppTypography.badgeChipLabel.copyWith(
                fontSize: 11,
                color: AppColors.goalPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoVideoPlaceholder extends StatelessWidget {
  const _NoVideoPlaceholder({
    required this.isPicking,
    required this.onPickMp4,
  });

  final bool isPicking;
  final VoidCallback onPickMp4;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.bgSurface.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.panel),
        border: Border.all(
          color: AppColors.bgSurface.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.videocam_off_outlined,
            size: 48,
            color: AppColors.bgSurface,
          ),
          const SizedBox(height: AppSpacing.gap),
          Text(
            'No local video linked yet.',
            style: AppTypography.screenTitle.copyWith(
              color: AppColors.bgSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Attach a local .mp4 file to jump straight to this moment.',
            style: AppTypography.bodyEventLog.copyWith(
              color: AppColors.borderSubtle,
            ),
          ),
          const SizedBox(height: AppSpacing.panelPadding),
          ElevatedButton.icon(
            onPressed: isPicking ? null : onPickMp4,
            icon: isPicking
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.bgSurface,
                    ),
                  )
                : const Icon(Icons.video_file_outlined),
            label: const Text('Attach Local MP4'),
          ),
        ],
      ),
    );
  }
}

class _VideoErrorPlaceholder extends StatelessWidget {
  const _VideoErrorPlaceholder({
    required this.message,
    required this.onRetry,
    required this.onPickAnother,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onPickAnother;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 480),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.panel),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.foulPrimary,
            size: 42,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Video Playback Error',
            style: AppTypography.screenTitle,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyEventLog.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.panelPadding),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
              const SizedBox(width: AppSpacing.gap),
              ElevatedButton(
                onPressed: onPickAnother,
                child: const Text('Pick Another MP4'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SeekPillButton extends StatelessWidget {
  const _SeekPillButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TactileSurface(
      onTap: onTap,
      borderRadius: AppRadius.button,
      backgroundColor: AppColors.hudSurface,
      borderColor: AppColors.hudBorder,
      bevelColor: AppColors.bgHeader,
      borderWidth: 1,
      bevelHeight: 2.0,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      child: Text(
        label,
        style: AppTypography.badgeChipLabel.copyWith(
          color: AppColors.hudSubText,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _ToolPillButton extends StatelessWidget {
  const _ToolPillButton({
    required this.tool,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final TelestrationTool tool;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  IconData get _icon {
    switch (tool) {
      case TelestrationTool.freehand:
        return Icons.draw;
      case TelestrationTool.box:
        return Icons.crop_square;
      case TelestrationTool.circle:
        return Icons.circle_outlined;
      case TelestrationTool.arrow:
        return Icons.arrow_outward;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tool.label,
      child: TactileSurface(
        onTap: onTap,
        borderRadius: AppRadius.button,
        backgroundColor:
            selected ? AppColors.attackPrimary : AppColors.hudSurface,
        borderColor: selected ? AppColors.attackPrimary : AppColors.hudBorder,
        bevelColor: selected ? AppColors.primaryLip : AppColors.bgHeader,
        borderWidth: 1,
        bevelHeight: selected ? 3.0 : 2.0,
        padding: EdgeInsets.symmetric(
          horizontal: showLabel ? 11 : 10,
          vertical: 7,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _icon,
              size: 17,
              color: selected ? AppColors.bgSurface : AppColors.hudSubText,
            ),
            if (showLabel) ...[
              const SizedBox(width: 5),
              Text(
                tool.label,
                style: AppTypography.badgeChipLabel.copyWith(
                  color: selected ? AppColors.bgSurface : AppColors.hudSubText,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ColorDotButton extends StatelessWidget {
  const _ColorDotButton({
    required this.telestrationColor,
    required this.selected,
    required this.onTap,
  });

  final TelestrationColor telestrationColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.bgSurface : Colors.transparent,
            width: 2.0,
          ),
        ),
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: telestrationColor.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.hudBorder,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: AppColors.hudBorder,
    );
  }
}
