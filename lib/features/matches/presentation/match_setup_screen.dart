import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tactical_background.dart';
import '../../../core/theme/tactile_surface.dart';
import '../../board_editor/application/board_editor_provider.dart';
import '../../board_editor/presentation/board_editor_screen.dart';
import '../../tagger/presentation/live_tagger_screen.dart';
import '../application/match_setup_provider.dart';

/// Layar 2: Setup Laga 30 Detik (Info Tim, Mode/Video Lokal, dan Kustomisasi Board).
class MatchSetupScreen extends ConsumerStatefulWidget {
  const MatchSetupScreen({super.key});

  @override
  ConsumerState<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends ConsumerState<MatchSetupScreen> {
  late final TextEditingController _homeController;
  late final TextEditingController _opponentController;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(matchSetupProvider);
    _homeController = TextEditingController(text: initial.homeName);
    _opponentController = TextEditingController(text: initial.opponentName);
  }

  @override
  void dispose() {
    _homeController.dispose();
    _opponentController.dispose();
    super.dispose();
  }

  void _openBoardEditor() {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const BoardEditorScreen(),
      ),
    );
  }

  Future<void> _handleStartMatch() async {
    final activeButtons = ref.read(activeBoardProvider).valueOrNull ?? [];
    final created =
        await ref.read(matchSetupProvider.notifier).startMatch(activeButtons);

    if (!mounted) return;

    if (created != null) {
      HapticFeedback.mediumImpact();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => LiveTaggerScreen(matchId: created.id),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final setupState = ref.watch(matchSetupProvider);
    final setupNotifier = ref.read(matchSetupProvider.notifier);
    final activeBoardAsync = ref.watch(activeBoardProvider);
    final activeButtonCount = activeBoardAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      body: TacticalGridBackground(
        child: Column(
          children: [
            _MatchSetupHudHeader(
              onBackTap: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Kolom Kiri — Match Details
                          Expanded(
                            child: TactileSurface(
                              borderRadius: AppRadius.panel,
                              padding: const EdgeInsets.all(
                                AppSpacing.panelPadding,
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const _PanelSectionHeader(
                                      icon: Icons.sports_soccer,
                                      title: 'Match Details',
                                    ),
                                    const SizedBox(height: AppSpacing.gap),
                                    // Input Home & Opponent bergaya fixture VS
                                    _VsFixtureInputs(
                                      homeController: _homeController,
                                      opponentController: _opponentController,
                                      onHomeChanged: setupNotifier.setHomeName,
                                      onOpponentChanged:
                                          setupNotifier.setOpponentName,
                                    ),
                                    const SizedBox(
                                      height: AppSpacing.screenMargin,
                                    ),
                                    Text(
                                      'Starting Half',
                                      style: AppTypography.bodyEventLog
                                          .copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _HalfChoiceButton(
                                            label: '1st Half',
                                            selected: setupState.half == 1,
                                            onTap: () =>
                                                setupNotifier.setHalf(1),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.gap),
                                        Expanded(
                                          child: _HalfChoiceButton(
                                            label: '2nd Half',
                                            selected: setupState.half == 2,
                                            onTap: () =>
                                                setupNotifier.setHalf(2),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: AppSpacing.screenMargin,
                                    ),
                                    // Slot inner Active Board
                                    _ActiveBoardSlot(
                                      isLoading: activeBoardAsync.isLoading,
                                      buttonCount: activeButtonCount,
                                      onCustomizeTap: _openBoardEditor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.screenMargin),
                          // Kolom Kanan — Mode & Local Video
                          Expanded(
                            child: TactileSurface(
                              borderRadius: AppRadius.panel,
                              padding: const EdgeInsets.all(
                                AppSpacing.panelPadding,
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const _PanelSectionHeader(
                                      icon: Icons.videocam_outlined,
                                      title: 'Mode & Local Video',
                                    ),
                                    const SizedBox(height: AppSpacing.gap),
                                    _ModeSelectorCard(
                                      title: 'Live / Fake Live',
                                      subtitle:
                                          'Tag live during the match. Attach & sync Kick-off at halftime.',
                                      badgeText: 'No Video Yet',
                                      icon: Icons.timer_outlined,
                                      selected: setupState.videoMode ==
                                          MatchVideoMode.liveWithoutVideo,
                                      onTap: () => setupNotifier.setVideoMode(
                                        MatchVideoMode.liveWithoutVideo,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.gap),
                                    _ModeSelectorCard(
                                      title: 'Post-Match Video',
                                      subtitle:
                                          'Link local .mp4 via URI reference (no file copying).',
                                      icon: Icons.video_file_outlined,
                                      selected: setupState.videoMode ==
                                          MatchVideoMode.postMatchVideo,
                                      onTap: () => setupNotifier.setVideoMode(
                                        MatchVideoMode.postMatchVideo,
                                      ),
                                      child: setupState.videoMode ==
                                              MatchVideoMode.postMatchVideo
                                          ? _LocalMp4Slot(
                                              isPicking:
                                                  setupState.isPickingVideo,
                                              fileName:
                                                  setupState.videoFileName,
                                              onPickTap:
                                                  setupNotifier.pickLocalMp4,
                                              onClearTap: setupNotifier
                                                  .clearSelectedVideo,
                                            )
                                          : null,
                                    ),
                                    if (setupState.videoError != null) ...[
                                      const SizedBox(height: AppSpacing.gap),
                                      _VideoErrorBanner(
                                        message: setupState.videoError!,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.screenMargin),
                    // Tombol CTA utama Start Match ber-bevel emerald
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: TactileSurface(
                        onTap: setupState.isSaving ? null : _handleStartMatch,
                        borderRadius: AppRadius.button,
                        backgroundColor: setupState.isSaving
                            ? AppColors.defensePrimary
                            : AppColors.restartPrimary,
                        borderColor: setupState.isSaving
                            ? AppColors.defensePrimary
                            : AppColors.restartPrimary,
                        bevelColor: setupState.isSaving
                            ? AppColors.defenseLip
                            : AppColors.launchLip,
                        borderWidth: 1,
                        bevelHeight: AppSpacing.tactileBottomBorder,
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (setupState.isSaving)
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.bgSurface,
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 24,
                                  color: AppColors.bgSurface,
                                ),
                              const SizedBox(width: 8),
                              Text(
                                setupState.isSaving
                                    ? 'Saving Match...'
                                    : 'Start Match',
                                style: AppTypography.tagButtonLabel.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.bgSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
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

class _MatchSetupHudHeader extends StatelessWidget {
  const _MatchSetupHudHeader({
    required this.onBackTap,
  });

  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    final showStatusPill = MediaQuery.sizeOf(context).width >= 680;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgHeader,
        border: Border(
          bottom: BorderSide(color: AppColors.hudBorder, width: 4),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenMargin,
        vertical: 10,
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
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.bgSurface,
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
              child: Text(
                'Match Setup',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.screenTitle.copyWith(
                  color: AppColors.bgSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (showStatusPill)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.hudSurface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.hudBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.offlineDot,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Pre-Match · 30s Setup',
                      style: AppTypography.badgeChipLabel.copyWith(
                        color: AppColors.hudSubText,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PanelSectionHeader extends StatelessWidget {
  const _PanelSectionHeader({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.subSurface,
            borderRadius: BorderRadius.circular(AppRadius.control),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Icon(
            icon,
            size: 18,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: AppTypography.screenTitle,
        ),
      ],
    );
  }
}

class _VsFixtureInputs extends StatelessWidget {
  const _VsFixtureInputs({
    required this.homeController,
    required this.opponentController,
    required this.onHomeChanged,
    required this.onOpponentChanged,
  });

  final TextEditingController homeController;
  final TextEditingController opponentController;
  final ValueChanged<String> onHomeChanged;
  final ValueChanged<String> onOpponentChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          children: [
            _TeamInputBox(
              label: 'HOME TEAM',
              controller: homeController,
              accentColor: AppColors.homeToggle,
              onChanged: onHomeChanged,
            ),
            const SizedBox(height: AppSpacing.gap),
            _TeamInputBox(
              label: 'OPPONENT TEAM',
              controller: opponentController,
              accentColor: AppColors.opponentToggle,
              onChanged: onOpponentChanged,
            ),
          ],
        ),
        IgnorePointer(
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.bgHeader,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.bgSurface, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              'VS',
              style: AppTypography.badgeChipLabel.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.bgSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TeamInputBox extends StatelessWidget {
  const _TeamInputBox({
    required this.label,
    required this.controller,
    required this.accentColor,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final Color accentColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: AppColors.borderSubtle, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.button - 1.5),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: accentColor,
                width: AppSpacing.leftAccentWidth,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: accentColor,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: AppTypography.badgeChipLabel.copyWith(
                        fontSize: 10,
                        letterSpacing: 0.6,
                      ),
                    ),
                    TextField(
                      controller: controller,
                      onChanged: onChanged,
                      style: AppTypography.tagButtonLabel.copyWith(
                        fontSize: 16,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(vertical: 2),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HalfChoiceButton extends StatelessWidget {
  const _HalfChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TactileSurface(
      onTap: onTap,
      borderRadius: AppRadius.button,
      backgroundColor: selected ? AppColors.attackSoft : AppColors.bgSurface,
      borderColor: selected ? AppColors.attackPrimary : AppColors.borderSubtle,
      bevelColor: selected ? AppColors.primaryLip : AppColors.cardBevel,
      borderWidth: selected ? 2.0 : 1.5,
      bevelHeight: 3.0,
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
      child: Center(
        child: Text(
          label,
          style: AppTypography.tagButtonLabel.copyWith(
            fontSize: 15,
            color:
                selected ? AppColors.primaryLip : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ActiveBoardSlot extends StatelessWidget {
  const _ActiveBoardSlot({
    required this.isLoading,
    required this.buttonCount,
    required this.onCustomizeTap,
  });

  final bool isLoading;
  final int buttonCount;
  final VoidCallback onCustomizeTap;

  static const _categoryDots = [
    AppColors.goalPrimary,
    AppColors.attackPrimary,
    AppColors.defensePrimary,
    AppColors.restartPrimary,
    AppColors.foulPrimary,
    AppColors.specialPrimary,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.subSurface,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: AppColors.borderSubtle, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Active Board',
                      style: AppTypography.tagButtonLabel.copyWith(
                        fontSize: 15,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Text(
                        isLoading ? 'Loading...' : '$buttonCount Buttons',
                        style: AppTypography.badgeChipLabel.copyWith(
                          color: AppColors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final dotColor in _categoryDots) ...[
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (dotColor != _categoryDots.last)
                        const SizedBox(width: 6),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TactileSurface(
            onTap: onCustomizeTap,
            borderRadius: AppRadius.button,
            backgroundColor: AppColors.bgSurface,
            borderColor: AppColors.cardBevel,
            bevelColor: AppColors.defensePrimary,
            borderWidth: 1.5,
            bevelHeight: 3.0,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.grid_view_rounded,
                  size: 17,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Customize Board',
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
    );
  }
}

class _ModeSelectorCard extends StatelessWidget {
  const _ModeSelectorCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.badgeText,
    this.child,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final String? badgeText;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return TactileSurface(
      onTap: onTap,
      borderRadius: AppRadius.button,
      backgroundColor: selected
          ? AppColors.attackSoft.withValues(alpha: 0.45)
          : AppColors.bgSurface,
      borderColor: selected ? AppColors.attackPrimary : AppColors.borderSubtle,
      bevelColor: selected ? AppColors.primaryLip : AppColors.cardBevel,
      borderWidth: selected ? 2.0 : 1.5,
      bevelHeight: AppSpacing.tactileBottomBorder,
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected ? AppColors.attackSoft : AppColors.subSurface,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Icon(
                  icon,
                  color: selected
                      ? AppColors.primaryLip
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: AppTypography.tagButtonLabel,
                        ),
                        if (badgeText != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.defenseSoft,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(
                              badgeText!,
                              style: AppTypography.badgeChipLabel.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTypography.bodyEventLog.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color:
                      selected ? AppColors.attackPrimary : AppColors.bgSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? AppColors.attackPrimary
                        : AppColors.cardBevel,
                    width: 2,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check,
                        size: 15,
                        color: AppColors.bgSurface,
                      )
                    : null,
              ),
            ],
          ),
          ?child,
        ],
      ),
    );
  }
}

class _LocalMp4Slot extends StatelessWidget {
  const _LocalMp4Slot({
    required this.isPicking,
    required this.fileName,
    required this.onPickTap,
    required this.onClearTap,
  });

  final bool isPicking;
  final String? fileName;
  final VoidCallback onPickTap;
  final VoidCallback onClearTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.gap),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: AppColors.cardBevel, width: 1.5),
      ),
      child: Row(
        children: [
          TactileSurface(
            onTap: isPicking ? null : onPickTap,
            borderRadius: AppRadius.control,
            backgroundColor: AppColors.bgSurface,
            borderColor: AppColors.cardBevel,
            bevelColor: AppColors.cardBevel,
            borderWidth: 1.2,
            bevelHeight: 2.0,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isPicking)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const Icon(
                    Icons.folder_open,
                    size: 17,
                    color: AppColors.textSecondary,
                  ),
                const SizedBox(width: 6),
                Text(
                  fileName == null ? 'Pick Local MP4' : 'Change MP4',
                  style: AppTypography.badgeChipLabel.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (fileName != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.restartSoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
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
                    Expanded(
                      child: Text(
                        fileName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.badgeChipLabel.copyWith(
                          color: AppColors.restartPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: onClearTap,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(
                          Icons.close,
                          size: 15,
                          color: AppColors.restartPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VideoErrorBanner extends StatelessWidget {
  const _VideoErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.foulSoft,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: AppColors.foulPrimary),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.foulPrimary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodyEventLog.copyWith(
                color: AppColors.foulPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
