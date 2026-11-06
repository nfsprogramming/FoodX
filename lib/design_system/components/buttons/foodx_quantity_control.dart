import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/dimens.dart';

enum FoodXQuantityControlStyle {
  solid, // Used in Food Details (background color, no border, larger)
  outlined, // Used in Cart (border, delete icon for qty 1)
  pill, // Used in Menu Lists (flame border, pill shape)
}

class FoodXQuantityControl extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final FoodXQuantityControlStyle style;

  const FoodXQuantityControl({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.style = FoodXQuantityControlStyle.outlined,
  });

  @override
  Widget build(BuildContext context) {
    switch (style) {
      case FoodXQuantityControlStyle.solid:
        return _buildSolid(context);
      case FoodXQuantityControlStyle.pill:
        return _buildPill(context);
      case FoodXQuantityControlStyle.outlined:
        return _buildOutlined(context);
    }
  }

  Widget _buildSolid(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? FoodXColors.darkCard : FoodXColors.cloud,
        borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrement,
            child: const Icon(
              Icons.remove,
              size: 24,
              color: FoodXColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Text(
              '$quantity',
              key: ValueKey<int>(quantity),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 16),
          InkWell(
            onTap: onIncrement,
            child: const Icon(Icons.add, size: 24, color: FoodXColors.flame),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlined(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? FoodXColors.darkCard : FoodXColors.white,
        border: Border.all(color: FoodXColors.border),
        borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrement,
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Icon(
                quantity == 1 ? Icons.delete_outline : Icons.remove,
                size: 18,
                color: quantity == 1
                    ? FoodXColors.error
                    : FoodXColors.textPrimaryLight,
              ),
            ),
          ),
          const SizedBox(width: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Text(
              '$quantity',
              key: ValueKey<int>(quantity),
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: onIncrement,
            child: const Padding(
              padding: EdgeInsets.all(4.0),
              child: Icon(Icons.add, size: 18, color: FoodXColors.flame),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPill(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 36,
      width: 90,
      decoration: BoxDecoration(
        color: isDark ? FoodXColors.darkCard : FoodXColors.white,
        border: Border.all(color: FoodXColors.flame),
        borderRadius: BorderRadius.circular(FoodXDimens.radiusPill),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          InkWell(
            onTap: onDecrement,
            child: const Icon(Icons.remove, size: 20, color: FoodXColors.flame),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Text(
              '$quantity',
              key: ValueKey<int>(quantity),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: FoodXColors.flame,
              ),
            ),
          ),
          InkWell(
            onTap: onIncrement,
            child: const Icon(Icons.add, size: 20, color: FoodXColors.flame),
          ),
        ],
      ),
    );
  }
}
