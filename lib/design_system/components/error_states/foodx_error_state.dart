import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/dimens.dart';
import '../buttons/foodx_button.dart';

class FoodXErrorState extends StatelessWidget {
  final String title;
  final String message;
  final String? technicalContext;
  final VoidCallback onRetry;

  const FoodXErrorState({
    super.key,
    required this.title,
    required this.message,
    this.technicalContext,
    required this.onRetry,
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
              color: FoodXColors.error.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline,
              size: 48,
              color: FoodXColors.error,
            ),
          ),
          const SizedBox(height: FoodXDimens.lg),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: FoodXDimens.sm),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: FoodXDimens.xl),
          FoodXButton(
            text: 'Try Again',
            type: FoodXButtonType.outline,
            onPressed: onRetry,
            width: 200,
          ),
        ],
      ),
    );
  }
}
