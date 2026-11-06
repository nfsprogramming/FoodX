import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/dimens.dart';
import '../buttons/foodx_button.dart';

class FoodXEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? primaryActionText;
  final VoidCallback? onPrimaryAction;

  const FoodXEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.primaryActionText,
    this.onPrimaryAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(FoodXDimens.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(FoodXDimens.lg),
            decoration: BoxDecoration(
              color: FoodXColors.tangerine.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: FoodXColors.tangerine),
          ),
          const SizedBox(height: FoodXDimens.lg),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: FoodXDimens.sm),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (primaryActionText != null && onPrimaryAction != null) ...[
            const SizedBox(height: FoodXDimens.xl),
            FoodXButton(
              text: primaryActionText!,
              onPressed: onPrimaryAction,
              width: 200,
            ),
          ],
        ],
      ),
    );
  }
}
