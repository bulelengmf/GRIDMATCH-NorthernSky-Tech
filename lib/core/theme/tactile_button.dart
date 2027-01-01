import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_theme.dart';

/// Tombol taktil bergaya sport-game (sudut 12dp, strip aksen kiri 4dp,
/// border bawah tebal 4dp, turun 2dp saat ditekan, dan slot header terpisah).
class TactileTagButton extends StatefulWidget {
  const TactileTagButton({
    super.key,
    required this.label,
    required this.accentColor,
    required this.softTintColor,
    required this.shadowColor,
    required this.onTap,
    this.isActive = false,
    this.badgeText,
    this.icon,
    this.headerLeading,
    this.headerTrailing,
    this.reserveHeaderSpace = false,
    this.leftAccentWidth = AppSpacing.leftAccentWidth,
  });

  final String label;
  final Color accentColor;
  final Color softTintColor;
  final Color shadowColor;
  final VoidCallback onTap;

  /// Menandai fase 2-tap yang sedang berjalan (menyala penuh dengan warna aksen).
  final bool isActive;
  final String? badgeText;
  final IconData? icon;

  /// Slot opsional di kiri atas header internal (mis. ikon drag atau hapus).
  final Widget? headerLeading;

  /// Slot opsional di kanan atas header internal (menggantikan pill badgeText jika diisi).
  final Widget? headerTrailing;

  /// Jika true, tinggi slot header tetap disisakan agar label sejajar vertikal dalam grid.
  final bool reserveHeaderSpace;
  final double leftAccentWidth;

  @override
  State<TactileTagButton> createState() => _TactileTagButtonState();
}

class _TactileTagButtonState extends State<TactileTagButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails _) {
    setState(() => _isPressed = true);
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
    widget.onTap();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    // Saat aktif (fase 2-tap berjalan) atau ditekan, latar berubah ke warna aksen/tint.
    final Color backgroundColor = widget.isActive
        ? widget.accentColor
        : (_isPressed ? widget.softTintColor : AppColors.bgSurface);
    final Color foregroundColor =
        widget.isActive ? AppColors.bgSurface : AppColors.textPrimary;
    final double bottomBorderHeight = _isPressed
        ? AppSpacing.tactilePressedBorder
        : AppSpacing.tactileBottomBorder;

    final Widget? trailingWidget = widget.headerTrailing ??
        (widget.badgeText != null
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: widget.isActive
                      ? AppColors.bgSurface.withValues(alpha: 0.22)
                      : widget.softTintColor,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: Text(
                  widget.badgeText!,
                  style: AppTypography.badgeChipLabel.copyWith(
                    fontSize: 10,
                    color: widget.isActive
                        ? AppColors.bgSurface
                        : widget.accentColor,
                  ),
                ),
              )
            : null);

    final bool hasHeaderContent =
        widget.headerLeading != null || trailingWidget != null;
    final bool showHeaderSlot = hasHeaderContent || widget.reserveHeaderSpace;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _isPressed ? 2.0 : 0.0, 0),
        constraints: const BoxConstraints(
          minHeight: AppSpacing.buttonMinHeight,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.button),
          border: Border.all(
            color: widget.isActive ? widget.accentColor : AppColors.borderSubtle,
            width: 1.5,
          ),
          boxShadow: _isPressed
              ? const []
              : [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.button - 1.5),
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: widget.accentColor,
                  width: widget.leftAccentWidth,
                ),
                bottom: BorderSide(
                  color: widget.shadowColor,
                  width: bottomBorderHeight,
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (showHeaderSlot)
                  SizedBox(
                    height: 20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        widget.headerLeading ?? const SizedBox.shrink(),
                        trailingWidget ?? const SizedBox.shrink(),
                      ],
                    ),
                  ),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(
                            widget.icon,
                            size: 20,
                            color: widget.isActive
                                ? AppColors.bgSurface
                                : widget.accentColor,
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          widget.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTypography.tagButtonLabel.copyWith(
                            color: foregroundColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
