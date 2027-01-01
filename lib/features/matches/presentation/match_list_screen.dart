import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tactical_background.dart';
import '../../../core/theme/tactile_surface.dart';
import '../../tagger/presentation/live_tagger_screen.dart';
import 'match_setup_screen.dart';

enum _MatchVideoFilter {
  all('All'),
  linked('Video Linked'),
  unlinked('No Video');

  const _MatchVideoFilter(this.label);
  final String label;
}

/// Layar 1: Beranda offline daftar laga tersimpan di Drift (SQLite).
class MatchListScreen extends ConsumerStatefulWidget {
  const MatchListScreen({super.key});

  @override
  ConsumerState<MatchListScreen> createState() => _MatchListScreenState();
}

class _MatchListScreenState extends ConsumerState<MatchListScreen> {
  _MatchVideoFilter _selectedFilter = _MatchVideoFilter.all;

  void _openNewMatch(BuildContext context) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MatchSetupScreen(),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    MatchRecord match,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Match?'),
        content: Text(
          'Remove "${match.homeName} vs ${match.opponentName}" from local storage?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.foulPrimary,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      final db = ref.read(appDatabaseProvider);
      await db.transaction(() async {
        await (db.delete(db.tagPresets)
              ..where((t) => t.matchId.equals(match.id)))
            .go();
        await (db.delete(db.matches)..where((t) => t.id.equals(match.id))).go();
      });

      if (!context.mounted) return;
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Match deleted.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to delete match from local database.'),
          backgroundColor: AppColors.foulPrimary,
        ),
      );
    }
  }

  void _openMatch(BuildContext context, MatchRecord match) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LiveTaggerScreen(matchId: match.id),
      ),
    );
  }

  List<MatchRecord> _applyFilter(List<MatchRecord> matches) {
    switch (_selectedFilter) {
      case _MatchVideoFilter.all:
        return matches;
      case _MatchVideoFilter.linked:
        return matches
            .where((m) => m.videoUri != null && m.videoUri!.isNotEmpty)
            .toList();
      case _MatchVideoFilter.unlinked:
        return matches
            .where((m) => m.videoUri == null || m.videoUri!.isEmpty)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchesAsync = ref.watch(matchesStreamProvider);

    return Scaffold(
      body: TacticalGridBackground(
        child: Column(
          children: [
            _MatchListHudHeader(
              onNewMatchTap: () => _openNewMatch(context),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                child: matchesAsync.when(
                  loading: () => const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: AppSpacing.gap),
                        Text('Loading matches...'),
                      ],
                    ),
                  ),
                  error: (_, _) => Center(
                    child: TactileSurface(
                      borderColor: AppColors.foulPrimary,
                      bevelColor: AppColors.foulLip,
                      padding: const EdgeInsets.all(AppSpacing.panelPadding),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 40,
                            color: AppColors.foulPrimary,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Unable to load local matches.',
                            style: AppTypography.screenTitle,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Please retry reading from the local SQLite database.',
                            style: AppTypography.bodyEventLog.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gap),
                          OutlinedButton.icon(
                            onPressed: () =>
                                ref.invalidate(matchesStreamProvider),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  data: (matches) {
                    if (matches.isEmpty) {
                      return Center(
                        child: TactileSurface(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 28,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.sports_soccer_outlined,
                                size: 48,
                                color: AppColors.attackPrimary,
                              ),
                              const SizedBox(height: AppSpacing.gap),
                              Text(
                                'No matches yet — tap + New Match to start.',
                                style: AppTypography.screenTitle,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Create a match for Live tagging or link a local .mp4 video.',
                                style: AppTypography.bodyEventLog.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.panelPadding),
                              ElevatedButton.icon(
                                onPressed: () => _openNewMatch(context),
                                icon: const Icon(Icons.add),
                                label: const Text('New Match'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final filteredMatches = _applyFilter(matches);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionFilterBar(
                          matchCount: filteredMatches.length,
                          selectedFilter: _selectedFilter,
                          onFilterChanged: (filter) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedFilter = filter);
                          },
                        ),
                        const SizedBox(height: AppSpacing.screenMargin),
                        Expanded(
                          child: filteredMatches.isEmpty
                              ? Center(
                                  child: TactileSurface(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                      vertical: 24,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.filter_list_off,
                                          size: 40,
                                          color: AppColors.textSecondary,
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        Text(
                                          'No matches in "${_selectedFilter.label}".',
                                          style: AppTypography.screenTitle
                                              .copyWith(fontSize: 18),
                                        ),
                                        const SizedBox(height: AppSpacing.gap),
                                        OutlinedButton(
                                          onPressed: () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _selectedFilter =
                                                _MatchVideoFilter.all);
                                          },
                                          child: const Text('Show All'),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    // 2 kolom untuk 840-1024dp, 3 kolom untuk >1024dp.
                                    final crossAxisCount =
                                        constraints.maxWidth >= 1000 ? 3 : 2;
                                    return GridView.builder(
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: crossAxisCount,
                                        crossAxisSpacing: AppSpacing.gap,
                                        mainAxisSpacing: AppSpacing.gap,
                                        mainAxisExtent: 196,
                                      ),
                                      itemCount: filteredMatches.length,
                                      itemBuilder: (context, index) {
                                        final match = filteredMatches[index];
                                        return _MatchCard(
                                          match: match,
                                          onTap: () =>
                                              _openMatch(context, match),
                                          onDelete: () =>
                                              _confirmDelete(context, match),
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchListHudHeader extends StatelessWidget {
  const _MatchListHudHeader({
    required this.onNewMatchTap,
  });

  final VoidCallback onNewMatchTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final showTagline = screenWidth >= 780;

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
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.hudSurface,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      border: Border.all(color: AppColors.hudBorder),
                    ),
                    padding: const EdgeInsets.all(7),
                    child: CustomPaint(
                      painter: _HudCourtIconPainter(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'GRIDMATCH',
                    style: AppTypography.screenTitle.copyWith(
                      color: AppColors.bgSurface,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (showTagline) ...[
                    const SizedBox(width: AppSpacing.gap),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.hudSurface,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.hudBorder),
                        ),
                        child: Text(
                          'Short break, sharp calls.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.badgeChipLabel.copyWith(
                            color: AppColors.hudSubText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                    'Offline Ready',
                    style: AppTypography.badgeChipLabel.copyWith(
                      color: AppColors.hudSubText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.gap),
            TactileSurface(
              onTap: onNewMatchTap,
              backgroundColor: AppColors.attackPrimary,
              borderColor: AppColors.attackPrimary,
              bevelColor: AppColors.primaryLip,
              borderRadius: AppRadius.button,
              borderWidth: 1,
              bevelHeight: AppSpacing.tactileBottomBorder,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.add,
                    size: 18,
                    color: AppColors.bgSurface,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'New Match',
                    style: AppTypography.tagButtonLabel.copyWith(
                      fontSize: 14,
                      color: AppColors.bgSurface,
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

class _HudCourtIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.bgSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 2, size.width - 2, size.height - 4),
      const Radius.circular(2),
    );
    canvas.drawRRect(rect, paint);
    canvas.drawLine(
      Offset(size.width / 2, 2),
      Offset(size.width / 2, size.height - 2),
      paint,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.height * 0.22,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SectionFilterBar extends StatelessWidget {
  const _SectionFilterBar({
    required this.matchCount,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final int matchCount;
  final _MatchVideoFilter selectedFilter;
  final ValueChanged<_MatchVideoFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Matches',
          style: AppTypography.screenTitle,
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Text(
            '$matchCount',
            style: AppTypography.badgeChipLabel.copyWith(
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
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
                  for (final filter in _MatchVideoFilter.values) ...[
                    _FilterChipButton(
                      label: filter.label,
                      selected: selectedFilter == filter,
                      onTap: () => onFilterChanged(filter),
                    ),
                    if (filter != _MatchVideoFilter.values.last)
                      const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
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
      borderRadius: AppRadius.pill,
      backgroundColor: selected ? AppColors.bgHeader : AppColors.bgSurface,
      borderColor: selected ? AppColors.bgHeader : AppColors.borderSubtle,
      bevelColor: selected ? AppColors.hudBorder : AppColors.cardBevel,
      borderWidth: 1.2,
      bevelHeight: selected ? 2.0 : 2.5,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Text(
        label,
        style: AppTypography.badgeChipLabel.copyWith(
          fontSize: 13,
          color: selected ? AppColors.bgSurface : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.onTap,
    required this.onDelete,
  });

  final MatchRecord match;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final hasVideo = match.videoUri != null && match.videoUri!.isNotEmpty;
    final halfLabel = match.half == 2 ? '2nd Half' : '1st Half';

    return TactileSurface(
      onTap: onTap,
      borderRadius: AppRadius.panel,
      leftAccentColor:
          hasVideo ? AppColors.restartPrimary : AppColors.defensePrimary,
      leftAccentWidth: 3.5,
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Baris Atas: Badge status video + tombol hapus
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: hasVideo
                      ? AppColors.restartSoft
                      : AppColors.defenseSoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasVideo ? Icons.videocam : Icons.videocam_off,
                      size: 14,
                      color: hasVideo
                          ? AppColors.restartPrimary
                          : AppColors.defensePrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      hasVideo ? 'Video Linked' : 'No Video',
                      style: AppTypography.badgeChipLabel.copyWith(
                        fontSize: 11,
                        color: hasVideo
                            ? AppColors.restartPrimary
                            : AppColors.defensePrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete Match',
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          // Baris Tengah: Tim Home & Opponent + Scoreboard mini gelap
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TeamNameRow(
                      name: match.homeName,
                      barColor: AppColors.homeToggle,
                    ),
                    const SizedBox(height: 6),
                    _TeamNameRow(
                      name: match.opponentName,
                      barColor: AppColors.opponentToggle,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgHeader,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(color: AppColors.hudBorder),
                ),
                child: Text(
                  '${match.homeScore} - ${match.opponentScore}',
                  style: AppTypography.matchClock.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          // Baris Bawah: Tanggal + Pill babak + Open >
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.borderSubtle),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          _formatDate(match.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.badgeChipLabel.copyWith(
                            fontSize: 12,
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
                          color: AppColors.subSurface,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Text(
                          halfLabel,
                          style: AppTypography.badgeChipLabel.copyWith(
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Open',
                      style: AppTypography.badgeChipLabel.copyWith(
                        color: AppColors.attackPrimary,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: AppColors.attackPrimary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamNameRow extends StatelessWidget {
  const _TeamNameRow({
    required this.name,
    required this.barColor,
  });

  final String name;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.screenTitle.copyWith(fontSize: 16),
          ),
        ),
      ],
    );
  }
}
