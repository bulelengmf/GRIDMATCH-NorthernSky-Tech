import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/button_bank.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tactical_background.dart';
import '../../../core/theme/tactile_button.dart';
import '../../../core/theme/tactile_surface.dart';
import '../application/board_editor_provider.dart';

enum _BankCategoryFilter {
  all('All', null),
  scoring('Scoring', TagCategory.goalScoring),
  attack('Attack', TagCategory.attackChances),
  defense('Defense', TagCategory.defensePressure),
  restarts('Restarts', TagCategory.restartsSetPieces),
  fouls('Fouls', TagCategory.foulsCardsTurnover),
  gk('GK', TagCategory.specialGk);

  const _BankCategoryFilter(this.label, this.category);
  final String label;
  final TagCategory? category;
}

/// Layar 3: Editor Drag & Drop untuk memilih dan menata tombol Active Board.
class BoardEditorScreen extends ConsumerStatefulWidget {
  const BoardEditorScreen({super.key});

  @override
  ConsumerState<BoardEditorScreen> createState() => _BoardEditorScreenState();
}

class _BoardEditorScreenState extends ConsumerState<BoardEditorScreen> {
  bool _isSaving = false;
  _BankCategoryFilter _selectedCategory = _BankCategoryFilter.all;

  Future<void> _saveLayout() async {
    setState(() => _isSaving = true);
    try {
      await ref.read(activeBoardProvider.notifier).saveLayout();
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Board layout saved.')),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save board layout to local database.'),
          backgroundColor: AppColors.foulPrimary,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeBoardAsync = ref.watch(activeBoardProvider);
    final notifier = ref.read(activeBoardProvider.notifier);
    final activeButtons = activeBoardAsync.valueOrNull ?? [];
    final activeKeys = activeButtons.map((b) => b.key).toSet();

    final visibleCategories = _selectedCategory.category == null
        ? TagCategory.values
        : [_selectedCategory.category!];

    return Scaffold(
      body: TacticalGridBackground(
        child: Column(
          children: [
            _BoardEditorHudHeader(
              onBackTap: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Panel Kiri (~40%): Button Bank
                    Expanded(
                      flex: 4,
                      child: TactileSurface(
                        borderRadius: AppRadius.panel,
                        padding: const EdgeInsets.all(AppSpacing.screenMargin),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Button Bank',
                                    style: AppTypography.screenTitle,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.subSurface,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.pill),
                                    border: Border.all(
                                      color: AppColors.borderSubtle,
                                    ),
                                  ),
                                  child: Text(
                                    '${ButtonBank.allButtons.length} Tags',
                                    style:
                                        AppTypography.badgeChipLabel.copyWith(
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '16 default + optional futsal tags',
                              style: AppTypography.badgeChipLabel,
                            ),
                            const SizedBox(height: AppSpacing.gap),
                            // Bar filter kategori horizontal (aman di 840dp)
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final filter
                                      in _BankCategoryFilter.values) ...[
                                    _CategoryFilterChip(
                                      label: filter.label,
                                      selected: _selectedCategory == filter,
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(
                                          () => _selectedCategory = filter,
                                        );
                                      },
                                    ),
                                    if (filter !=
                                        _BankCategoryFilter.values.last)
                                      const SizedBox(width: 6),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gap),
                            Expanded(
                              child: ListView(
                                children: [
                                  for (final category in visibleCategories)
                                    _CategorySection(
                                      category: category,
                                      buttons: ButtonBank.allButtons
                                          .where((b) => b.category == category)
                                          .toList(),
                                      activeKeys: activeKeys,
                                      onQuickAdd: (button) {
                                        HapticFeedback.selectionClick();
                                        notifier.addButton(button);
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.screenMargin),
                    // Panel Kanan (~60%): Active Board
                    Expanded(
                      flex: 6,
                      child: activeBoardAsync.when(
                        loading: () => const TactileSurface(
                          borderRadius: AppRadius.panel,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, _) => TactileSurface(
                          borderRadius: AppRadius.panel,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: AppColors.foulPrimary,
                                  size: 36,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Failed to load Active Board preset.',
                                  style: AppTypography.screenTitle,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                OutlinedButton(
                                  onPressed: () =>
                                      ref.invalidate(activeBoardProvider),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        data: (buttons) => _ActiveBoardDropZone(
                          buttons: buttons,
                          onDropFromBank: (button, targetIndex) {
                            HapticFeedback.lightImpact();
                            notifier.addButton(
                              button,
                              targetIndex: targetIndex,
                            );
                          },
                          onReorder: (oldIndex, newIndex) {
                            HapticFeedback.selectionClick();
                            notifier.reorderButtons(oldIndex, newIndex);
                          },
                          onRemove: (buttonKey) {
                            HapticFeedback.selectionClick();
                            notifier.removeButton(buttonKey);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Footer Putih Pinned
            _PinnedBottomActionBar(
              activeCount: activeButtons.length,
              isSaving: _isSaving,
              onResetDefault: () {
                HapticFeedback.selectionClick();
                notifier.resetToDefault();
              },
              onClearAll: activeButtons.isEmpty
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      notifier.clearAll();
                    },
              onSaveLayout: _isSaving ? null : _saveLayout,
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardEditorHudHeader extends StatelessWidget {
  const _BoardEditorHudHeader({
    required this.onBackTap,
  });

  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    final showHintPill = MediaQuery.sizeOf(context).width >= 720;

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
                'Board Editor',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.screenTitle.copyWith(
                  color: AppColors.bgSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (showHintPill)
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
                    const Icon(
                      Icons.drag_indicator,
                      size: 16,
                      color: AppColors.hudSubText,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Drag cards to board or tap +',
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

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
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
      bevelHeight: selected ? 1.5 : 2.0,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      child: Text(
        label,
        style: AppTypography.badgeChipLabel.copyWith(
          fontSize: 11,
          color: selected ? AppColors.bgSurface : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.category,
    required this.buttons,
    required this.activeKeys,
    required this.onQuickAdd,
  });

  final TagCategory category;
  final List<TagButtonDefinition> buttons;
  final Set<String> activeKeys;
  final ValueChanged<TagButtonDefinition> onQuickAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: category.primaryColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                category.label,
                style: AppTypography.badgeChipLabel.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final button in buttons)
                _DraggableBankChip(
                  button: button,
                  isAdded: activeKeys.contains(button.key),
                  onTap: () => onQuickAdd(button),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DraggableBankChip extends StatelessWidget {
  const _DraggableBankChip({
    required this.button,
    required this.isAdded,
    required this.onTap,
  });

  final TagButtonDefinition button;
  final bool isAdded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chip = TactileSurface(
      onTap: isAdded ? null : onTap,
      borderRadius: AppRadius.button,
      backgroundColor: isAdded ? AppColors.subSurface : AppColors.bgSurface,
      borderColor: isAdded ? AppColors.borderSubtle : button.accentColor,
      bevelColor: isAdded ? AppColors.borderSubtle : button.shadowColor,
      borderWidth: 1.5,
      bevelHeight: isAdded ? 0 : 2.5,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            button.label,
            style: AppTypography.bodyEventLog.copyWith(
              fontSize: 13,
              color: isAdded ? AppColors.textSecondary : AppColors.textPrimary,
            ),
          ),
          if (button.isTwoTap) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: button.softTintColor,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Text(
                '2-TAP',
                style: AppTypography.badgeChipLabel.copyWith(
                  fontSize: 10,
                  color: button.accentColor,
                ),
              ),
            ),
          ],
          const SizedBox(width: 6),
          Icon(
            isAdded ? Icons.check : Icons.add,
            size: 16,
            color: isAdded ? AppColors.restartPrimary : button.accentColor,
          ),
        ],
      ),
    );

    if (isAdded) {
      return chip;
    }

    return Draggable<TagButtonDefinition>(
      data: button,
      // Umpan balik drag: scale 1.05 + bayangan lembut sesuai DESIGN_SYSTEM.md.
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.05,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(AppRadius.button),
              border: Border.all(color: button.accentColor, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.16),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              button.label,
              style: AppTypography.tagButtonLabel.copyWith(fontSize: 14),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.45, child: chip),
      child: chip,
    );
  }
}

class _ActiveBoardDropZone extends StatelessWidget {
  const _ActiveBoardDropZone({
    required this.buttons,
    required this.onDropFromBank,
    required this.onReorder,
    required this.onRemove,
  });

  final List<TagButtonDefinition> buttons;
  final void Function(TagButtonDefinition button, int? targetIndex)
      onDropFromBank;
  final void Function(int oldIndex, int newIndex) onReorder;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount =
        buttons.length <= 4 ? 2 : (screenWidth > 1024 ? 4 : 3);

    return DragTarget<TagButtonDefinition>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) => onDropFromBank(details.data, null),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;

        return TactileSurface(
          borderRadius: AppRadius.panel,
          backgroundColor: isHovering
              ? AppColors.attackSoft.withValues(alpha: 0.35)
              : AppColors.bgSurface,
          borderColor:
              isHovering ? AppColors.attackPrimary : AppColors.borderSubtle,
          bevelColor:
              isHovering ? AppColors.primaryLip : AppColors.cardBevel,
          borderWidth: isHovering ? 2.0 : 1.5,
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Active Board',
                    style: AppTypography.screenTitle,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      '(Drag cards to reorder)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.badgeChipLabel,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '$crossAxisCount cols',
                    style: AppTypography.badgeChipLabel.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap),
              Expanded(
                child: buttons.isEmpty
                    ? Center(
                        child: _DashedDropCue(
                          isActive: isHovering,
                          label:
                              'Active Board is empty — drop buttons from Button Bank here',
                        ),
                      )
                    : Column(
                        children: [
                          Expanded(
                            child: GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: AppSpacing.gap,
                                mainAxisSpacing: AppSpacing.gap,
                                mainAxisExtent: buttons.length <= 4 ? 116 : 102,
                              ),
                              itemCount: buttons.length,
                              itemBuilder: (context, index) {
                                final button = buttons[index];
                                return _ActiveBoardTile(
                                  key: ValueKey(button.key),
                                  index: index,
                                  button: button,
                                  onDropFromBank: (dropped) =>
                                      onDropFromBank(dropped, index),
                                  onReorder: onReorder,
                                  onRemove: () => onRemove(button.key),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _DashedDropCue(
                            isActive: isHovering,
                            label: '+ Drop Here to Append Tag',
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActiveBoardTile extends StatelessWidget {
  const _ActiveBoardTile({
    super.key,
    required this.index,
    required this.button,
    required this.onDropFromBank,
    required this.onReorder,
    required this.onRemove,
  });

  final int index;
  final TagButtonDefinition button;
  final ValueChanged<TagButtonDefinition> onDropFromBank;
  final void Function(int oldIndex, int newIndex) onReorder;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tileContent = TactileTagButton(
      label: button.label,
      accentColor: button.accentColor,
      softTintColor: button.softTintColor,
      shadowColor: button.shadowColor,
      reserveHeaderSpace: true,
      headerLeading: const Icon(
        Icons.drag_indicator,
        size: 16,
        color: AppColors.textSecondary,
      ),
      headerTrailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (button.isTwoTap) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: button.softTintColor,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Text(
                '2-TAP',
                style: AppTypography.badgeChipLabel.copyWith(
                  fontSize: 9,
                  color: button.accentColor,
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(
                Icons.close,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      onTap: () {},
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != index,
      onAcceptWithDetails: (details) => onReorder(details.data, index),
      builder: (context, reorderCandidates, _) {
        final isReorderHover = reorderCandidates.isNotEmpty;
        return DragTarget<TagButtonDefinition>(
          onWillAcceptWithDetails: (_) => true,
          onAcceptWithDetails: (details) => onDropFromBank(details.data),
          builder: (context, bankCandidates, _) {
            final isHighlighted = isReorderHover || bankCandidates.isNotEmpty;
            return LongPressDraggable<int>(
              data: index,
              delay: const Duration(milliseconds: 120),
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: 170,
                  height: 96,
                  child: Transform.scale(
                    scale: 1.05,
                    child: TactileTagButton(
                      label: button.label,
                      accentColor: button.accentColor,
                      softTintColor: button.softTintColor,
                      shadowColor: button.shadowColor,
                      badgeText: button.isTwoTap ? '2-TAP' : null,
                      onTap: () {},
                    ),
                  ),
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.35,
                child: tileContent,
              ),
              child: isHighlighted
                  ? CustomPaint(
                      foregroundPainter: const _DashedBorderPainter(
                        color: AppColors.attackPrimary,
                        radius: AppRadius.button,
                      ),
                      child: tileContent,
                    )
                  : tileContent,
            );
          },
        );
      },
    );
  }
}

class _DashedDropCue extends StatelessWidget {
  const _DashedDropCue({
    required this.isActive,
    required this.label,
  });

  final bool isActive;
  final String label;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: isActive ? AppColors.primaryLip : AppColors.attackPrimary,
        radius: AppRadius.button,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.attackSoft
              : AppColors.attackSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add_circle_outline,
              size: 18,
              color: AppColors.primaryLip,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.badgeChipLabel.copyWith(
                  fontSize: 13,
                  color: AppColors.primaryLip,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 7.0;
    const dashSpace = 5.0;
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

class _PinnedBottomActionBar extends StatelessWidget {
  const _PinnedBottomActionBar({
    required this.activeCount,
    required this.isSaving,
    required this.onResetDefault,
    required this.onClearAll,
    required this.onSaveLayout,
  });

  final int activeCount;
  final bool isSaving;
  final VoidCallback onResetDefault;
  final VoidCallback? onClearAll;
  final VoidCallback? onSaveLayout;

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
    final showCategoryDots = MediaQuery.sizeOf(context).width >= 920;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(
          top: BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenMargin,
        vertical: 10,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.attackSoft,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                'Active: $activeCount Buttons',
                style: AppTypography.badgeChipLabel.copyWith(
                  color: AppColors.primaryLip,
                  fontSize: 13,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (showCategoryDots) ...[
              const SizedBox(width: AppSpacing.gap),
              for (final dotColor in _categoryDots) ...[
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                if (dotColor != _categoryDots.last) const SizedBox(width: 6),
              ],
            ],
            const Spacer(),
            Flexible(
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.end,
                children: [
                  TactileSurface(
                    onTap: onResetDefault,
                    borderRadius: AppRadius.button,
                    backgroundColor: AppColors.bgSurface,
                    borderColor: AppColors.cardBevel,
                    bevelColor: AppColors.defensePrimary,
                    borderWidth: 1.5,
                    bevelHeight: 3.0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      'Reset to Default (16)',
                      style: AppTypography.badgeChipLabel.copyWith(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  TactileSurface(
                    onTap: onClearAll,
                    borderRadius: AppRadius.button,
                    backgroundColor: onClearAll == null
                        ? AppColors.subSurface
                        : AppColors.bgSurface,
                    borderColor: onClearAll == null
                        ? AppColors.borderSubtle
                        : AppColors.foulSoft,
                    bevelColor: onClearAll == null
                        ? AppColors.borderSubtle
                        : AppColors.foulLip,
                    borderWidth: 1.5,
                    bevelHeight: onClearAll == null ? 0 : 3.0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      'Clear All',
                      style: AppTypography.badgeChipLabel.copyWith(
                        fontSize: 13,
                        color: onClearAll == null
                            ? AppColors.textSecondary
                            : AppColors.foulPrimary,
                      ),
                    ),
                  ),
                  TactileSurface(
                    onTap: onSaveLayout,
                    borderRadius: AppRadius.button,
                    backgroundColor: AppColors.attackPrimary,
                    borderColor: AppColors.attackPrimary,
                    bevelColor: AppColors.primaryLip,
                    borderWidth: 1,
                    bevelHeight: AppSpacing.tactileBottomBorder,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSaving)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.bgSurface,
                            ),
                          )
                        else
                          const Icon(
                            Icons.check,
                            size: 18,
                            color: AppColors.bgSurface,
                          ),
                        const SizedBox(width: 6),
                        Text(
                          isSaving ? 'Saving...' : 'Save Layout',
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
          ],
        ),
      ),
    );
  }
}
