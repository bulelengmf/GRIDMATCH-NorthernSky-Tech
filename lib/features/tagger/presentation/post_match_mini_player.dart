import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/platform/local_video_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../application/match_clock_provider.dart';

/// Pemutar video ringkas (collapsible) di atas Active Board untuk mode Post-Match.
class PostMatchMiniPlayer extends StatefulWidget {
  const PostMatchMiniPlayer({
    super.key,
    required this.videoUri,
    required this.onPositionChanged,
  });

  final String videoUri;
  final ValueChanged<int?> onPositionChanged;

  @override
  State<PostMatchMiniPlayer> createState() => _PostMatchMiniPlayerState();
}

class _PostMatchMiniPlayerState extends State<PostMatchMiniPlayer> {
  VideoPlayerController? _controller;
  bool _isExpanded = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  @override
  void didUpdateWidget(covariant PostMatchMiniPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUri != widget.videoUri) {
      _initController();
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initController() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    _controller?.removeListener(_onTick);
    await _controller?.dispose();
    _controller = null;

    try {
      final accessible = await LocalVideoPicker.canAccessUri(widget.videoUri);
      if (!accessible) {
        if (!mounted) return;
        widget.onPositionChanged(null);
        setState(() {
          _isLoading = false;
          _errorMessage = 'Video access lost or file moved.';
        });
        return;
      }

      final controller = LocalVideoPicker.createController(widget.videoUri);
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      controller.addListener(_onTick);
      widget.onPositionChanged(controller.value.position.inMilliseconds);
      setState(() {
        _controller = controller;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      widget.onPositionChanged(null);
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load local video.';
      });
    }
  }

  void _onTick() {
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      widget.onPositionChanged(controller.value.position.inMilliseconds);
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _seekRelative(int deltaMs) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final current = controller.value.position.inMilliseconds;
    final maxMs = controller.value.duration.inMilliseconds;
    final target = (current + deltaMs).clamp(0, maxMs);
    await controller.seekTo(Duration(milliseconds: target));
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final isReady = controller != null && controller.value.isInitialized;
    final posMs = isReady ? controller.value.position.inMilliseconds : 0;
    final durMs = isReady ? controller.value.duration.inMilliseconds : 0;
    final progress = durMs > 0 ? (posMs / durMs).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.bgHeader,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: AppColors.hudBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bilah kontrol ringkas (~48dp): Post-Match, MM:SS / MM:SS, progress line, -5s, Play, +5s, expand
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.videocam,
                    size: 17,
                    color: AppColors.homeToggle,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Post-Match',
                    style: AppTypography.badgeChipLabel.copyWith(
                      color: AppColors.bgSurface,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isReady
                        ? '${formatClockMs(posMs)} / ${formatClockMs(durMs)}'
                        : (_isLoading ? 'Loading...' : 'Error'),
                    style: AppTypography.badgeChipLabel.copyWith(
                      color: AppColors.hudSubText,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (isReady) ...[
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                          backgroundColor: AppColors.hudSurface,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.attackPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _MiniSeekButton(
                      label: '-5s',
                      onTap: () => _seekRelative(-5000),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () {
                        if (controller.value.isPlaying) {
                          controller.pause();
                        } else {
                          controller.play();
                        }
                      },
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: AppColors.attackPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          controller.value.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow,
                          color: AppColors.bgSurface,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _MiniSeekButton(
                      label: '+5s',
                      onTap: () => _seekRelative(5000),
                    ),
                  ] else ...[
                    const Spacer(),
                    if (_errorMessage != null) ...[
                      Flexible(
                        child: Text(
                          _errorMessage!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.badgeChipLabel.copyWith(
                            color: AppColors.foulSoft,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _initController,
                        child: const Text('Retry'),
                      ),
                    ],
                  ],
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => setState(() => _isExpanded = !_isExpanded),
                    tooltip: _isExpanded ? 'Collapse Video' : 'Expand Video',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.hudSubText,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded && isReady)
            SizedBox(
              height: 150,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: VideoPlayer(controller),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniSeekButton extends StatelessWidget {
  const _MiniSeekButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.hudSurface,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: AppColors.hudBorder),
        ),
        child: Text(
          label,
          style: AppTypography.badgeChipLabel.copyWith(
            fontSize: 11,
            color: AppColors.hudSubText,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
