import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/dimens.dart';
import '../../../core/theme/shadows.dart';
import '../../../core/theme/motion.dart';

class FoodXCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool useShadow;
  final Color? backgroundColor;

  const FoodXCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.useShadow = true,
    this.backgroundColor,
  });

  @override
  State<FoodXCard> createState() => _FoodXCardState();
}

class _FoodXCardState extends State<FoodXCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: FoodXMotion.micro);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.975).animate(
      CurvedAnimation(parent: _controller, curve: FoodXMotion.springSubtle),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isNavigating = false;

  void _onTapDown(TapDownDetails details) {
    if (widget.onTap != null &&
        !_isNavigating &&
        !FoodXMotion.shouldReduceMotion(context)) {
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) async {
    if (widget.onTap != null && !_isNavigating) {
      _isNavigating = true;
      if (!FoodXMotion.shouldReduceMotion(context)) {
        // Wait for the down animation to complete if it hasn't
        if (_controller.isAnimating ||
            _controller.status != AnimationStatus.completed) {
          await _controller.forward();
        }
      }

      widget.onTap!();

      // Reverse after a tiny delay so the transition looks smooth
      if (mounted) {
        _controller.reverse();
      }

      // Debounce rapid taps
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _isNavigating = false;
      });
    }
  }

  void _onTapCancel() {
    if (widget.onTap != null && !_isNavigating) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBg = isDark ? FoodXColors.darkCard : FoodXColors.white;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) =>
            Transform.scale(scale: _scaleAnimation.value, child: child),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? defaultBg,
            borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
            boxShadow: widget.useShadow && !isDark ? FoodXShadows.soft : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: widget.onTap != null
                ? InkWell(
                    onTap: () {}, // Handled by GestureDetector for the scale, but we want the ripple
                    borderRadius: BorderRadius.circular(
                      FoodXDimens.radiusMedium,
                    ),
                    splashColor: FoodXColors.border.withAlpha(50),
                    highlightColor: FoodXColors.border.withAlpha(20),
                    child: Padding(
                      padding:
                          widget.padding ??
                          const EdgeInsets.all(FoodXDimens.md),
                      child: widget.child,
                    ),
                  )
                : Padding(
                    padding:
                        widget.padding ?? const EdgeInsets.all(FoodXDimens.md),
                    child: widget.child,
                  ),
          ),
        ),
      ),
    );
  }
}
