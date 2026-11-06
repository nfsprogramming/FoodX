import 'package:flutter/material.dart';

import '../../core/di.dart';
import '../../models/payment_method.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../design_system/components/cards/foodx_card.dart';

class PaymentSelectionSheet extends StatelessWidget {
  const PaymentSelectionSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(FoodXDimens.radiusLarge),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(FoodXDimens.lg),
              child: Row(
                children: [
                  Text(
                    'Select Payment Method',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Flexible(child: _buildPaymentList(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentList(BuildContext context) {
    return ListenableBuilder(
      listenable: di.userController,
      builder: (context, _) {
        final methods =
            di.userController.currentUser?.savedPaymentMethods ?? [];
        final selectedId = di.userController.selectedPaymentMethod?.id;

        if (methods.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(FoodXDimens.xl),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.payment_outlined,
                    size: 48,
                    color: FoodXColors.border,
                  ),
                  const SizedBox(height: FoodXDimens.md),
                  Text(
                    'No payment methods',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
          shrinkWrap: true,
          children: [
            ...methods.map((method) {
              final isSelected = method.id == selectedId;

              IconData icon;
              switch (method.type) {
                case PaymentMethodType.upi:
                  icon = Icons.account_balance_wallet;
                  break;
                case PaymentMethodType.card:
                  icon = Icons.credit_card;
                  break;
                case PaymentMethodType.cashOnDelivery:
                  icon = Icons.money;
                  break;
                case PaymentMethodType.wallet:
                  icon = Icons.account_balance_wallet;
                  break;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: FoodXDimens.md),
                child: FoodXCard(
                  onTap: () {
                    di.userController.selectPaymentMethod(method);
                    Navigator.pop(context);
                  },
                  padding: const EdgeInsets.all(FoodXDimens.md),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: FoodXColors.cloud,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icon, color: FoodXColors.textPrimaryLight),
                      ),
                      const SizedBox(width: FoodXDimens.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    method.displayName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                if (method.isDefault) ...[
                                  const SizedBox(width: FoodXDimens.sm),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FoodXColors.success.withAlpha(25),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'DEFAULT',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: FoodXColors.success,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              method.maskedDetails,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: FoodXColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: isSelected
                            ? FoodXColors.flame
                            : FoodXColors.border,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: FoodXDimens.xl),
          ],
        );
      },
    );
  }
}
