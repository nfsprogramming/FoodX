import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../design_system/components/images/foodx_image.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../../design_system/components/buttons/foodx_button.dart';
import '../../design_system/components/buttons/foodx_quantity_control.dart';
import '../tracking/tracking_screen.dart';
import 'address_selection_sheet.dart';
import 'payment_selection_sheet.dart';
import '../../design_system/components/sheets/auth_bottom_sheet.dart';
import '../../core/di.dart';
import '../../models/cart_item.dart';
import '../../models/payment_method.dart';
import '../../models/order.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isPlacingOrder = false;
  final TextEditingController _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _updateQuantity(CartItem item, int delta) {
    if (delta > 0) {
      di.cartController.increaseQuantity(item);
    } else {
      di.cartController.decreaseQuantity(item);
    }
  }

  Future<void> _placeOrder() async {
    if (_isPlacingOrder) return;

    // Pre-submission validation
    if (di.cartController.items.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Your cart is empty.')));
      return;
    }

    if (!di.userController.isAuthenticated) {
      AuthBottomSheet.show(
        context,
        onAuthComplete: () {
          // Re-trigger place order check after auth
          _placeOrder();
        },
        showGuestOption: false,
      );
      return;
    }

    if (di.userController.selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a delivery address.')),
      );
      return;
    }

    if (di.userController.selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method.')),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final items = List<CartItem>.from(di.cartController.items);
      final restaurantId = items.first.foodItem.restaurantId;
      final restaurant = di.restaurantController.restaurants.firstWhere(
        (r) => r.id == restaurantId,
      );

      final newOrder = Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        restaurant: restaurant,
        items: items,
        address: di.userController.selectedAddress!.id,
        paymentInformation: di.userController.selectedPaymentMethod!.type.name,
        subtotal: di.cartController.subtotal,
        deliveryFee: di.cartController.deliveryFee,
        tax: di.cartController.tax,
        discount: di.cartController.discount,
        total: di.cartController.total,
        status: OrderStatus.confirmed,
        createdAt: DateTime.now(),
        estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 30)),
      );

      await di.orderController.createOrder(newOrder);

      di.cartController.clearCart();

      if (mounted) {
        setState(() => _isPlacingOrder = false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TrackingScreen(orderId: newOrder.id),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to place order: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([di.cartController, di.userController]),
      builder: (context, _) {
        final items = di.cartController.items;

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.surface,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              children: [
                Text(
                  'Your Cart',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (items.isNotEmpty)
                  Text(
                    '${items.length} items',
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: FoodXColors.textSecondary),
                  ),
              ],
            ),
            centerTitle: true,
          ),
          body: items.isEmpty
              ? _buildEmptyCart()
              : LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 800) {
                      return _buildDesktopLayout();
                    }
                    return _buildMobileLayout();
                  },
                ),
          bottomNavigationBar:
              items.isNotEmpty && MediaQuery.of(context).size.width <= 800
              ? _buildBottomCTA()
              : null,
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // LAYOUTS
  // ---------------------------------------------------------------------------

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCartItemsList(),
          _buildAddMoreFood(),
          _buildDivider(),
          _buildCouponSection(),
          _buildDivider(),
          _buildPriceBreakdown(),
          _buildDivider(),
          _buildDeliveryAddress(),
          _buildDivider(),
          _buildDeliveryInstructions(),
          _buildDivider(),
          _buildPaymentMethod(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.only(right: FoodXDimens.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCartItemsList(),
                      _buildAddMoreFood(),
                      _buildDivider(),
                      _buildCouponSection(),
                      _buildDivider(),
                      _buildDeliveryAddress(),
                      _buildDivider(),
                      _buildDeliveryInstructions(),
                      const SizedBox(height: FoodXDimens.xl),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildPriceBreakdown(),
                    const SizedBox(height: FoodXDimens.lg),
                    _buildPaymentMethod(),
                    const SizedBox(height: FoodXDimens.xl),
                    _buildBottomCTA(isDesktop: true),
                    const SizedBox(height: FoodXDimens.xl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // COMPONENTS
  // ---------------------------------------------------------------------------

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: FoodXColors.border,
          ),
          const SizedBox(height: FoodXDimens.xl),
          Text(
            'Nothing here yet',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: FoodXDimens.sm),
          Text(
            'Find something worth craving.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: FoodXColors.textSecondary),
          ),
          const SizedBox(height: FoodXDimens.xl),
          FoodXButton(
            text: 'Explore Food',
            onPressed: () => Navigator.pop(context),
            width: 200,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FoodXDimens.lg,
        vertical: FoodXDimens.md,
      ),
      child: Container(height: 1, color: FoodXColors.border.withAlpha(100)),
    );
  }

  Widget _buildCartItemsList() {
    final items = di.cartController.items;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
      child: Column(
        children: items.map((item) {
          // Wrap in a dismissible for subtle native feel or just animated size
          return _CartItemWidget(
            key: ValueKey(
              item.foodItem.id + item.selectedCustomizations.join(','),
            ),
            item: item,
            onIncrement: () => _updateQuantity(item, 1),
            onDecrement: () => _updateQuantity(item, -1),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAddMoreFood() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FoodXDimens.lg,
        vertical: FoodXDimens.md,
      ),
      child: InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              const Icon(Icons.add_circle_outline, color: FoodXColors.flame),
              const SizedBox(width: FoodXDimens.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Still hungry?',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Add more from The Spice Gallery',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: FoodXColors.flame,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCouponSection() {
    final appliedCoupon = di.cartController.appliedCoupon;
    final couponError = di.cartController.couponError;
    final isApplying = di.cartController.isApplyingCoupon;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Offers & Benefits',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: FoodXDimens.md),
          if (appliedCoupon != null)
            Container(
              padding: const EdgeInsets.all(FoodXDimens.md),
              decoration: BoxDecoration(
                color: FoodXColors.success.withAlpha(20),
                borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
                border: Border.all(color: FoodXColors.success.withAlpha(50)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: FoodXColors.success),
                  const SizedBox(width: FoodXDimens.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${appliedCoupon.code} Applied',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: FoodXColors.success,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        Text(
                          '-₹${di.cartController.discount.toInt()}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: FoodXColors.success),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      _couponController.clear();
                      di.cartController.removeCoupon();
                    },
                    child: Text(
                      'Remove',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _couponController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Enter coupon code',
                      errorText: couponError,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          FoodXDimens.radiusMedium,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: FoodXDimens.md,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: FoodXDimens.md),
                SizedBox(
                  height: 48,
                  child: FoodXButton(
                    text: isApplying ? 'Applying...' : 'Apply',
                    onPressed: isApplying
                        ? null
                        : () {
                            if (_couponController.text.trim().isNotEmpty) {
                              di.cartController.applyCoupon(
                                _couponController.text,
                              );
                            }
                          },
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown() {
    final subtotal = di.cartController.subtotal.toInt();
    final deliveryFee = di.cartController.deliveryFee.toInt();
    final tax = di.cartController.tax.toInt();
    final discount = di.cartController.discount.toInt();
    final total = di.cartController.total.toInt();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bill details',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: FoodXDimens.md),
          _buildPriceRow('Item total', subtotal),
          if (deliveryFee > 0) ...[
            const SizedBox(height: FoodXDimens.sm),
            _buildPriceRow('Delivery fee', deliveryFee),
          ],
          if (tax > 0) ...[
            const SizedBox(height: FoodXDimens.sm),
            _buildPriceRow('Taxes', tax),
          ],
          if (discount > 0) ...[
            const SizedBox(height: FoodXDimens.sm),
            _buildPriceRow('Discount', -discount, color: FoodXColors.success),
          ],
          const SizedBox(height: FoodXDimens.md),
          Container(height: 1, color: FoodXColors.border.withAlpha(100)),
          const SizedBox(height: FoodXDimens.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Pay',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              Text(
                '₹$total',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, int amount, {Color? color}) {
    final displayAmount = amount < 0 ? '-₹${amount.abs()}' : '₹$amount';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
        Text(
          displayAmount,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }

  Widget _buildDeliveryAddress() {
    final selectedAddress = di.userController.selectedAddress;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Deliver to',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: FoodXDimens.md),
          FoodXCard(
            onTap: () {
              if (!di.userController.isAuthenticated) {
                AuthBottomSheet.show(
                  context,
                  onAuthComplete: () {},
                  showGuestOption: false,
                );
                return;
              }
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: const AddressSelectionSheet(),
                ),
              );
            },
            padding: const EdgeInsets.all(FoodXDimens.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: FoodXColors.flame),
                const SizedBox(width: FoodXDimens.md),
                Expanded(
                  child: selectedAddress != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedAddress.label.toUpperCase(),
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${selectedAddress.addressLine1}\n${selectedAddress.city}, ${selectedAddress.state}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: FoodXColors.textSecondary),
                            ),
                          ],
                        )
                      : Text(
                          'Select Delivery Address',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                ),
                Text(
                  'Change',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: FoodXColors.flame,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryInstructions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delivery instructions',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: FoodXDimens.md),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildInstructionChip(
                  'Leave at door',
                  Icons.door_front_door_outlined,
                ),
                const SizedBox(width: 8),
                _buildInstructionChip(
                  'Call when outside',
                  Icons.phone_outlined,
                ),
                const SizedBox(width: 8),
                _buildInstructionChip(
                  'Don\'t ring bell',
                  Icons.notifications_off_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionChip(String label, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? FoodXColors.darkCard : FoodXColors.cloud,
        borderRadius: BorderRadius.circular(FoodXDimens.radiusPill),
        border: Border.all(color: FoodXColors.border.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: FoodXColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: FoodXColors.textPrimaryLight,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethod() {
    final selectedPaymentMethod = di.userController.selectedPaymentMethod;

    IconData icon = Icons.payment;
    if (selectedPaymentMethod != null) {
      switch (selectedPaymentMethod.type) {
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
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment method',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: FoodXDimens.md),
          FoodXCard(
            onTap: () {
              if (!di.userController.isAuthenticated) {
                AuthBottomSheet.show(
                  context,
                  onAuthComplete: () {},
                  showGuestOption: false,
                );
                return;
              }
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const PaymentSelectionSheet(),
              );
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
                      Text(
                        selectedPaymentMethod?.displayName ??
                            'Select Payment Method',
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (selectedPaymentMethod != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          selectedPaymentMethod.maskedDetails,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: FoodXColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: FoodXColors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCTA({bool isDesktop = false}) {
    final total = di.cartController.total.toInt();

    final bool isReady =
        di.cartController.items.isNotEmpty &&
        di.userController.selectedAddress != null &&
        di.userController.selectedPaymentMethod != null;

    Widget ctaContent = InkWell(
      onTap: _placeOrder,
      borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
        decoration: BoxDecoration(
          color: isReady ? FoodXColors.flame : FoodXColors.border,
          borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
        ),
        child: _isPlacingOrder
            ? const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '₹$total',
                    style: TextStyle(
                      color: isReady ? Colors.white : FoodXColors.textSecondary,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Place Order',
                    style: TextStyle(
                      color: isReady ? Colors.white : FoodXColors.textSecondary,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
      ),
    );

    if (isDesktop) {
      return ctaContent;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(
        FoodXDimens.lg,
        FoodXDimens.md,
        FoodXDimens.lg,
        32,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(
              Theme.of(context).brightness == Brightness.dark ? 50 : 10,
            ),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(child: ctaContent),
    );
  }
}

// ---------------------------------------------------------------------------
// CART ITEM WIDGET
// ---------------------------------------------------------------------------
class _CartItemWidget extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _CartItemWidget({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FoodXDimens.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          FoodXImage(imageUrl: item.foodItem.imageUrl, height: 72, width: 72),
          const SizedBox(width: FoodXDimens.md),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.foodItem.name,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (item.selectedCustomizations.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.selectedCustomizations.join(' · '),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: FoodXColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  '₹${item.foodItem.price.toInt()}',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          // Quantity Control
          FoodXQuantityControl(
            quantity: item.quantity,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
            style: FoodXQuantityControlStyle.outlined,
          ),
        ],
      ),
    );
  }
}
