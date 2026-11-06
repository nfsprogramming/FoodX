import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/dimens.dart';

enum FoodXBadgeType { offer, rating, veg, nonVeg, info }

class FoodXBadge extends StatelessWidget {
  final String text;
  final FoodXBadgeType type;
  final IconData? icon;

  const FoodXBadge({
    super.key,
    required this.text,
    this.type = FoodXBadgeType.info,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    IconData? defaultIcon;

    switch (type) {
      case FoodXBadgeType.offer:
        bgColor = FoodXColors.tangerine.withValues(alpha: 0.15);
        textColor = FoodXColors.tangerine;
        defaultIcon = Icons.local_offer_outlined;
        break;
      case FoodXBadgeType.rating:
        bgColor = FoodXColors.success.withValues(alpha: 0.15);
        textColor = FoodXColors.success;
        defaultIcon = Icons.star;
        break;
      case FoodXBadgeType.veg:
        bgColor = FoodXColors.success.withValues(alpha: 0.15);
        textColor = FoodXColors.success;
        defaultIcon = Icons.eco;
        break;
      case FoodXBadgeType.nonVeg:
        bgColor = FoodXColors.error.withValues(alpha: 0.15);
        textColor = FoodXColors.error;
        defaultIcon = Icons.restaurant;
        break;
      case FoodXBadgeType.info:
        final isDark = Theme.of(context).brightness == Brightness.dark;
        bgColor = isDark
            ? FoodXColors.white.withValues(alpha: 0.1)
            : FoodXColors.black.withValues(alpha: 0.05);
        textColor = isDark ? FoodXColors.white : FoodXColors.textPrimaryLight;
        break;
    }

    final displayIcon = icon ?? defaultIcon;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FoodXDimens.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(FoodXDimens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (displayIcon != null) ...[
            Icon(displayIcon, size: 14, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: textColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
