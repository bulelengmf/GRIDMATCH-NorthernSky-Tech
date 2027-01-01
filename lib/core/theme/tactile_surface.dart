import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_theme.dart';

/// Kartu/panel permukaan putih bergaya taktil (radius 12dp/16dp, border 1.5dp,
/// bevel bawah solid 3dp-4dp) dengan opsional aksi tekan dan strip aksen kiri.
class TactileSurface extends StatefulWidget {
  const TactileSurface({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = AppRadius.panel,
    this.backgroundColor = AppColors.bgSurface,
    this.borderColor = AppColors.borderSubtle,
    this.bevelColor = AppColors.cardBevel,
    this.borderWidth = 1.5,
    this.bevelHeight = AppSpacing.tactileBottomBorder,
    this.leftAccentColor,
    this.leftAccentWidth = AppSpacing.leftAccentWidth,
    this.padding,
    this.margin,
    this.enableHaptics = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final Color backgroundColor;
  final Color borderColor;
  final Color bevelColor;
  final double borderWidth;
  final double bevelHeight;
  final Color? leftAccentColor;
  final double leftAccentWidth;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool enableHaptics;

  @override
  State<TactileSurface> createState() => _TactileSurfaceState();
}

class _TactileSurfaceState extends State<TactileSurface> {
  bool _isPressed = false;

  bool get _isInteractive => widget.onTap != null;

  void _handleTapDown(TapDownDetails _) {
    if (!_isInteractive) return;
    setState(() => _isPressed = true);
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
  }

  void _handleTapUp(TapUpDetails _) {
    if (!_isInteractive) return;
    setState(() => _isPressed = false);
    widget.onTap?.call();
  }

  void _handleTapCancel() {
    if (!_isInteractive) return;
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final currentBevel =
        _isPressed ? AppSpacing.tactilePressedBorder : widget.bevelHeight;
    final innerRadius = (widget.borderRadius - widget.borderWidth).clamp(
      0.0,
      widget.borderRadius,
    );

    final surface = AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      curve: Curves.easeOut,
      margin: widget.margin,
      transform: Matrix4.translationValues(0, _isPressed ? 2.0 : 0.0, 0),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: widget.borderColor,
          width: widget.borderWidth,
        ),
        boxShadow: _isPressed
            ? const []
            : [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            border: Border(
              left: widget.leftAccentColor != null
                  ? BorderSide(
                      color: widget.leftAccentColor!,
                      width: widget.leftAccentWidth,
                    )
                  : BorderSide.none,
              bottom: currentBevel > 0
                  ? BorderSide(
                      color: widget.bevelColor,
                      width: currentBevel,
                    )
                  : BorderSide.none,
            ),
          ),
          child: widget.child,
        ),
      ),
    );

    if (!_isInteractive) {
      return surface;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: surface,
    );
  }
}
