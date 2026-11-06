import 'package:flutter/material.dart';

import '../../../core/di.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/dimens.dart';
import '../buttons/foodx_button.dart';

class AuthBottomSheet extends StatelessWidget {
  final VoidCallback onAuthComplete;
  final VoidCallback? onGuestContinue;
  final bool showGuestOption;

  const AuthBottomSheet({
    super.key,
    required this.onAuthComplete,
    this.onGuestContinue,
    this.showGuestOption = true,
  });

  static void show(
    BuildContext context, {
    required VoidCallback onAuthComplete,
    VoidCallback? onGuestContinue,
    bool showGuestOption = true,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AuthBottomSheet(
        onAuthComplete: onAuthComplete,
        onGuestContinue: onGuestContinue,
        showGuestOption: showGuestOption,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: const EdgeInsets.only(
        left: FoodXDimens.xl,
        right: FoodXDimens.xl,
        top: FoodXDimens.xl,
        bottom: FoodXDimens.xxl,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: FoodXDimens.xl),
                decoration: BoxDecoration(
                  color: isDark
                      ? FoodXColors.cloud.withAlpha(50)
                      : FoodXColors.cloud,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: FoodXColors.flame.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                color: FoodXColors.flame,
                size: 32,
              ),
            ),
            const SizedBox(height: FoodXDimens.lg),
            Text(
              'Sign in required',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: FoodXDimens.sm),
            Text(
              'Sign in to sync your saved locations, orders, and favorites.',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: FoodXColors.textSecondary),
            ),
            const SizedBox(height: FoodXDimens.xxl),
            ListenableBuilder(
              listenable: di.userController,
              builder: (context, _) {
                final isLoading = di.userController.isLoading;
                return FoodXButton(
                  text: isLoading ? 'Signing in...' : 'Sign in with Google',
                  onPressed: isLoading
                      ? () {}
                      : () async {
                          await di.userController.signInWithGoogle();
                          if (context.mounted) {
                            Navigator.of(context).pop();
                            onAuthComplete();
                          }
                        },
                );
              },
            ),
            if (showGuestOption) ...[
              const SizedBox(height: FoodXDimens.md),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onGuestContinue?.call();
                  },
                  child: const Text(
                    'Continue as Guest',
                    style: TextStyle(
                      color: FoodXColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
