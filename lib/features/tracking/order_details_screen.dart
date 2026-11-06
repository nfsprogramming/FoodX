import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/di.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../design_system/components/buttons/foodx_button.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../../models/order.dart';
import 'tracking_screen.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  Order? _order;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchOrder();
  }

  Future<void> _fetchOrder() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final order = await di.orderRepository.getOrder(widget.orderId);
      setState(() {
        _order = order;
        _isLoading = false;
        if (order == null) {
          _error = 'Order not found';
        }
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load order';
        _isLoading = false;
      });
    }
  }

  String _formatStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.onTheWay:
        return 'On The Way';
      case OrderStatus.arriving:
        return 'Arriving';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color _getStatusColor(OrderStatus status) {
    if (status == OrderStatus.delivered) return FoodXColors.success;
    if (status == OrderStatus.cancelled) return FoodXColors.error;
    return FoodXColors.flame;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Order Details',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: FoodXColors.flame),
      );
    }

    if (_error != null || _order == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Order unavailable',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'This order could not be found.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: FoodXColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: FoodXColors.flame,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(FoodXDimens.radiusLarge),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Back to Orders',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            if (_error != 'Order not found') ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: _fetchOrder,
                child: Text(
                  'Retry',
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final order = _order!;
    final date = DateFormat('MMM d, yyyy • h:mm a').format(order.createdAt);
    final statusStr = _formatStatus(order.status);
    final statusColor = _getStatusColor(order.status);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(FoodXDimens.lg),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Header
              Text(
                order.restaurant.name,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                'Order #${order.id}',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                date,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: FoodXColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
                ),
                child: Text(
                  statusStr,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: FoodXDimens.xl),

              // Items
              Text(
                'Your Order',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: FoodXDimens.md),
              if (order.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32.0),
                  child: Center(child: Text('This order has no items.')),
                )
              else
                FoodXCard(
                  padding: const EdgeInsets.all(FoodXDimens.md),
                  child: Column(
                    children: [
                      ...order.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.quantity} ×',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: FoodXColors.textSecondary,
                                    ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.foodItem.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    if (item
                                        .selectedCustomizations
                                        .isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        item.selectedCustomizations.join(', '),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              color: FoodXColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Text(
                                '₹${(item.foodItem.price * item.quantity).toInt()}',
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              const SizedBox(height: FoodXDimens.xl),

              // Pricing
              Text(
                'Payment Summary',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: FoodXDimens.md),
              FoodXCard(
                padding: const EdgeInsets.all(FoodXDimens.md),
                child: Column(
                  children: [
                    _buildPriceRow(
                      context,
                      'Subtotal',
                      '₹${order.subtotal.toInt()}',
                    ),
                    const SizedBox(height: 8),
                    _buildPriceRow(
                      context,
                      'Delivery Fee',
                      '₹${order.deliveryFee.toInt()}',
                    ),
                    if (order.tax > 0) ...[
                      const SizedBox(height: 8),
                      _buildPriceRow(context, 'Tax', '₹${order.tax.toInt()}'),
                    ],
                    if (order.discount > 0) ...[
                      const SizedBox(height: 8),
                      _buildPriceRow(
                        context,
                        'Discount Applied',
                        '−₹${order.discount.toInt()}',
                        isDiscount: true,
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Divider(color: FoodXColors.border),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '₹${order.total.toInt()}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FoodXDimens.xl),

              // Address & Payment
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivery Address',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          order.address,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: FoodXColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payment Method',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          order.paymentInformation,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: FoodXColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FoodXDimens.xxl),

              // Track Order
              if (order.status != OrderStatus.delivered &&
                  order.status != OrderStatus.cancelled) ...[
                FoodXButton(
                  text: 'Track Order',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TrackingScreen(orderId: order.id),
                      ),
                    );
                  },
                ),
                const SizedBox(height: FoodXDimens.md),
              ],

              // Reorder
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      FoodXDimens.radiusMedium,
                    ),
                  ),
                  side: const BorderSide(color: FoodXColors.border),
                ),
                onPressed: () {
                  // Integration boundary: if a reorder mechanism exists, it would clear
                  // the cart and add these exact items. Since we don't have this fully
                  // built, we will just show a snackbar.
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reorder action triggered')),
                  );
                },
                child: Text(
                  'Reorder this exact meal',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(
    BuildContext context,
    String label,
    String value, {
    bool isDiscount = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: isDiscount ? FoodXColors.mint : null),
        ),
      ],
    );
  }
}
