import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/dimens.dart';
import '../../../core/theme/motion.dart';

enum FoodXButtonType { primary, secondary, outline, destructive }

class FoodXButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final FoodXButtonType type;
  final bool isLoading;
  final Widget? icon;
  final double? width;

  const FoodXButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = FoodXButtonType.primary,
    this.isLoading = false,
    this.icon,
    this.width,
  });

  @override
  State<FoodXButton> createState() => _FoodXButtonState();
}

class _FoodXButtonState extends State<FoodXButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: FoodXMotion.micro);
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.97,
    ).animate(CurvedAnimation(parent: _controller, curve: FoodXMotion.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null &&
        !widget.isLoading &&
        !FoodXMotion.shouldReduceMotion(context)) {
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.reverse();
      widget.onPressed!();
    }
  }

  void _onTapCancel() {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = widget.onPressed == null;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    Color backgroundColor;
    Color textColor;
    Border? border;

    switch (widget.type) {
      case FoodXButtonType.primary:
        backgroundColor = isDisabled ? FoodXColors.border : FoodXColors.flame;
        textColor = isDisabled ? FoodXColors.textMutedLight : FoodXColors.white;
        break;
      case FoodXButtonType.secondary:
        backgroundColor = isDark ? FoodXColors.darkCard : FoodXColors.cloud;
        textColor = isDark ? FoodXColors.white : FoodXColors.textPrimaryLight;
        if (isDisabled) {
          textColor = FoodXColors.textMutedLight;
        }
        break;
      case FoodXButtonType.outline:
        backgroundColor = Colors.transparent;
        textColor = isDark ? FoodXColors.white : FoodXColors.textPrimaryLight;
        border = Border.all(color: FoodXColors.border, width: 1.5);
        if (isDisabled) {
          textColor = FoodXColors.textMutedLight;
        }
        break;
      case FoodXButtonType.destructive:
        backgroundColor = FoodXColors.error.withValues(alpha: 0.1);
        textColor = FoodXColors.error;
        if (isDisabled) {
          backgroundColor = FoodXColors.border;
          textColor = FoodXColors.textMutedLight;
        }
        break;
    }

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) =>
            Transform.scale(scale: _scaleAnimation.value, child: child),
        child: AnimatedContainer(
          duration: FoodXMotion.normal,
          curve: FoodXMotion.easeOut,
          width: widget.width ?? double.infinity,
          height: FoodXDimens.buttonHeight,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
            border: border,
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(textColor),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        widget.icon!,
                        const SizedBox(width: FoodXDimens.sm),
                      ],
                      Text(
                        widget.text,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: textColor),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
