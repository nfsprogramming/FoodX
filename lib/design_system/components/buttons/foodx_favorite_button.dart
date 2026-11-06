import 'package:flutter/material.dart';

import '../../../models/restaurant.dart';
import '../../../models/food_item.dart';
import '../../../core/di.dart';
import '../../../core/theme/colors.dart';
import '../sheets/auth_bottom_sheet.dart';

class FoodXFavoriteButton extends StatefulWidget {
  final Restaurant? restaurant;
  final FoodItem? foodItem;
  final double size;
  final EdgeInsets padding;
  final bool hasBackground;

  const FoodXFavoriteButton({
    super.key,
    this.restaurant,
    this.foodItem,
    this.size = 24.0,
    this.padding = const EdgeInsets.all(8.0),
    this.hasBackground = true,
  });

  @override
  State<FoodXFavoriteButton> createState() => _FoodXFavoriteButtonState();
}

class _FoodXFavoriteButtonState extends State<FoodXFavoriteButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _id {
    if (widget.restaurant != null) return widget.restaurant!.id;
    if (widget.foodItem != null) return widget.foodItem!.id;
    return '';
  }

  void _handleToggle(bool isFavorite) {
    if (_isAnimating || _id.isEmpty) return;

    if (!di.userController.isAuthenticated) {
      AuthBottomSheet.show(
        context,
        onAuthComplete: () {
          // Could automatically toggle favorite here, but forcing a user tap after auth is often safer
        },
        showGuestOption: false,
      );
      return;
    }

    setState(() {
      _isAnimating = true;
    });

    if (widget.restaurant != null) {
      di.favoritesController.toggleRestaurant(widget.restaurant!);
    } else if (widget.foodItem != null) {
      di.favoritesController.toggleFood(widget.foodItem!);
    }

    _controller.forward(from: 0.0).then((_) {
      if (mounted) {
        setState(() {
          _isAnimating = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_id.isEmpty) return const SizedBox.shrink();

    return ListenableBuilder(
      listenable: di.favoritesController,
      builder: (context, child) {
        final isFavorite = di.favoritesController.isFavorite(_id);

        Widget icon = Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          size: widget.size,
          color: isFavorite ? FoodXColors.flame : FoodXColors.textSecondary,
        );

        if (widget.hasBackground) {
          icon = Container(
            padding: widget.padding,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface
                  .withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: icon,
          );
        }

        return GestureDetector(
          onTap: () => _handleToggle(isFavorite),
          behavior: HitTestBehavior.opaque,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: widget.hasBackground
                ? icon
                : Padding(padding: widget.padding, child: icon),
          ),
        );
      },
    );
  }
}
