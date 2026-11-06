import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../../design_system/components/buttons/foodx_button.dart';
import '../../design_system/components/images/foodx_image.dart';

import 'package:intl/intl.dart';

import '../../core/di.dart';
import '../../models/order.dart';
import 'tracking_screen.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      di.orderController.loadOrders();
    });
  }

  Future<void> _handleRefresh() async {
    await di.orderController.loadOrders();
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
      body: ListenableBuilder(
        listenable: di.orderController,
        builder: (context, _) {
          if (di.orderController.isLoading &&
              di.orderController.orderHistory.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: FoodXColors.flame),
            );
          }

          if (di.orderController.error != null &&
              di.orderController.orderHistory.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Couldn't load your orders."),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _handleRefresh,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          final orders = List<Order>.from(di.orderController.orderHistory)
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'No orders yet',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Your next great meal is waiting.'),
                  const SizedBox(height: 24),
                  FoodXButton(
                    text: 'Explore Food',
                    onPressed: () {
                      // Would navigate to Home in a real app if possible, or pop back if modal.
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    },
                  ),
                ],
              ),
            );
          }

          final activeOrders = orders
              .where(
                (o) =>
                    o.status != OrderStatus.delivered &&
                    o.status != OrderStatus.cancelled,
              )
              .toList();
          final pastOrders = orders
              .where(
                (o) =>
                    o.status == OrderStatus.delivered ||
                    o.status == OrderStatus.cancelled,
              )
              .toList();

          return RefreshIndicator(
            onRefresh: _handleRefresh,
            color: FoodXColors.flame,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverAppBar(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  pinned: true,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Orders',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      Text(
                        'Everything you\'ve ordered with FOODX',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: FoodXColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(FoodXDimens.lg),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      if (activeOrders.isNotEmpty) ...[
                        ...activeOrders.map(
                          (order) => _buildActiveOrder(context, order),
                        ),
                        const SizedBox(height: FoodXDimens.xxl),
                      ],
                      if (pastOrders.isNotEmpty) ...[
                        Text(
                          'Past Orders',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: FoodXDimens.md),
                        ...pastOrders.map(
                          (order) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: FoodXDimens.md,
                            ),
                            child: _buildPastOrderCard(context, order),
                          ),
                        ),
                      ],
                      const SizedBox(height: 120), // Bottom nav padding
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveOrder(BuildContext context, Order order) {
    final summary = order.items.isEmpty
        ? 'No items'
        : '${order.items.first.foodItem.name}${order.items.length > 1 ? ' + ${order.items.length - 1} items' : ''}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: FoodXColors.flame,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Active Order',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: FoodXColors.flame,
              ),
            ),
          ],
        ),
        const SizedBox(height: FoodXDimens.md),
        FoodXCard(
          onTap: () {
            // We use di.orderController.activeOrder = order internally or pass order.
            // TrackingScreen uses di.orderController.activeOrder so let's set it if possible,
            // but for now we just push TrackingScreen. di.orderController already maintains activeOrder.
            // Wait, what if there are multiple active orders? The controller only supports one.
            // For now, let's just push TrackingScreen.
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TrackingScreen(orderId: order.id),
              ),
            );
          },
          padding: const EdgeInsets.all(FoodXDimens.md),
          child: Row(
            children: [
              FoodXImage(
                imageUrl: order.restaurant.imageUrl,
                width: 64,
                height: 64,
                borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
              ),
              const SizedBox(width: FoodXDimens.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.restaurant.name,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      summary,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: FoodXColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatStatus(order.status),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: FoodXColors.flame,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: FoodXColors.textSecondary),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPastOrderCard(BuildContext context, Order order) {
    final summary = order.items.isEmpty
        ? 'No items'
        : '${order.items.first.foodItem.name}${order.items.length > 1 ? ' + ${order.items.length - 1} items' : ''}';
    final date = DateFormat('MMM d, yyyy').format(order.createdAt);
    final statusStr = _formatStatus(order.status);
    final statusColor = _getStatusColor(order.status);

    return FoodXCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(orderId: order.id),
          ),
        );
      },
      padding: const EdgeInsets.all(FoodXDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FoodXImage(
                imageUrl: order.restaurant.imageUrl,
                width: 48,
                height: 48,
                borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
              ),
              const SizedBox(width: FoodXDimens.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.restaurant.name,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: FoodXColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '$date · ₹${order.total.toInt()}',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            statusStr,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: FoodXDimens.md),
          Divider(color: FoodXColors.border.withAlpha(50), height: 1),
          const SizedBox(height: FoodXDimens.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: 36,
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Items added to cart')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: FoodXColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        FoodXDimens.radiusLarge,
                      ),
                    ),
                  ),
                  child: Text(
                    'Reorder',
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
