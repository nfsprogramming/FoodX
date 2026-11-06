import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';

import '../../design_system/components/images/foodx_image.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../../core/di.dart';
import '../../models/order.dart';
import '../../models/cart_item.dart';

import '../../features/tracking/order_details_screen.dart';

class TrackingScreen extends StatefulWidget {
  final String orderId;

  const TrackingScreen({super.key, required this.orderId});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  Order? _order;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final order = await di.orderRepository.getOrder(widget.orderId);
      if (mounted) {
        setState(() {
          _order = order;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.confirmed:
        return 'Order confirmed';
      case OrderStatus.preparing:
        return 'Preparing your food';
      case OrderStatus.ready:
        return 'Your order is ready';
      case OrderStatus.pickedUp:
        return 'Picked up';
      case OrderStatus.onTheWay:
        return 'On the way';
      case OrderStatus.arriving:
        return 'Arriving soon';
      case OrderStatus.delivered:
        return 'Enjoy your meal!';
      case OrderStatus.cancelled:
        return 'Order cancelled';
    }
  }

  String _getSubText(OrderStatus status) {
    switch (status) {
      case OrderStatus.confirmed:
        return 'The restaurant has received your order.';
      case OrderStatus.preparing:
        return 'The kitchen is working on your order.';
      case OrderStatus.ready:
        return 'Your food is ready for pickup.';
      case OrderStatus.pickedUp:
      case OrderStatus.onTheWay:
        return 'Your food is heading toward you.';
      case OrderStatus.arriving:
        return 'Your delivery partner is nearby.';
      case OrderStatus.delivered:
        return 'Your order has been delivered.';
      case OrderStatus.cancelled:
        return 'This order has been cancelled.';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _order == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error ?? 'Order not found.'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadOrder, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final order = _order!;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 800) {
            return _buildDesktopLayout(order);
          }
          return _buildMobileLayout(order);
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // LAYOUTS
  // ---------------------------------------------------------------------------

  Widget _buildMobileLayout(Order order) {
    return Stack(
      children: [
        // Map Area
        Positioned.fill(
          child: Column(
            children: [
              _buildHeader(order),
              Expanded(child: _buildMapPlaceholder()),
              const SizedBox(height: 100), // Space for collapsed panel
            ],
          ),
        ),

        // Draggable Bottom Panel
        DraggableScrollableSheet(
          initialChildSize: 0.4,
          minChildSize: 0.25,
          maxChildSize: 0.85,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: CustomScrollView(
                controller: scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _buildDragHandle()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: FoodXDimens.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCurrentStatusInfo(order),
                          const SizedBox(height: FoodXDimens.xl),
                          _buildRestaurantCard(order),
                          const SizedBox(height: FoodXDimens.xl),
                          _buildOrderSummary(order),
                          const SizedBox(height: FoodXDimens.xl),
                          _buildViewOrderDetailsButton(order),
                          const SizedBox(height: FoodXDimens.xl),
                          _buildHelpAction(),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(Order order) {
    return Row(
      children: [
        // Left Side: Map
        Expanded(
          flex: 6,
          child: Stack(
            children: [
              _buildMapPlaceholder(),
              Positioned(top: 0, left: 0, right: 0, child: _buildHeader(order)),
            ],
          ),
        ),
        // Right Side: Tracking Info
        Container(width: 1, color: FoodXColors.border.withAlpha(100)),
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(FoodXDimens.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCurrentStatusInfo(order),
                  const SizedBox(height: FoodXDimens.xl),
                  _buildRestaurantCard(order),
                  const SizedBox(height: FoodXDimens.xl),
                  _buildOrderSummary(order),
                  const SizedBox(height: FoodXDimens.xl),
                  _buildViewOrderDetailsButton(order),
                  const SizedBox(height: FoodXDimens.xl),
                  _buildHelpAction(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // COMPONENTS
  // ---------------------------------------------------------------------------

  Widget _buildHeader(Order order) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: Theme.of(context).colorScheme.surface.withAlpha(240),
        padding: const EdgeInsets.symmetric(
          horizontal: FoodXDimens.md,
          vertical: FoodXDimens.sm,
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const Spacer(),
            Column(
              children: [
                Text(
                  'Order #${order.id}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                Text(
                  'Placed on ${DateFormat('MMM d, yyyy • h:mm a').format(order.createdAt)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: FoodXColors.textSecondary,
                  ),
                ),
              ],
            ),
            const Spacer(),
            const SizedBox(width: 48), // Balance for back button
          ],
        ),
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      color: isDark ? FoodXColors.darkCard : FoodXColors.border.withAlpha(50),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map_outlined,
              size: 48,
              color: FoodXColors.textSecondary.withAlpha(127),
            ),
            const SizedBox(height: FoodXDimens.sm),
            Text(
              'Map preview unavailable',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: FoodXColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: FoodXColors.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildCurrentStatusInfo(Order order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                _getStatusText(order.status),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: FoodXColors.flame,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadOrder,
              tooltip: 'Refresh Status',
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _getSubText(order.status),
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
        if (order.status != OrderStatus.delivered &&
            order.status != OrderStatus.cancelled) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: FoodXColors.mint.withAlpha(20),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.access_time,
                  size: 16,
                  color: FoodXColors.mint,
                ),
                const SizedBox(width: 6),
                Text(
                  'Estimated arrival: ${DateFormat('h:mm a').format(order.estimatedDeliveryTime)}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: FoodXColors.mint,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'Last updated: ${DateFormat('h:mm a').format(DateTime.now())}',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
      ],
    );
  }

  // Removed fake Rider details and map timeline as instructed

  Widget _buildRestaurantCard(Order order) {
    return FoodXCard(
      padding: const EdgeInsets.all(FoodXDimens.md),
      child: Row(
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
                  'From',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: FoodXColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  order.restaurant.name,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(Order order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Order details',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: FoodXDimens.md),
        ...order.items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: _buildOrderItem(item),
          ),
        ),
        const SizedBox(height: FoodXDimens.sm),
        Container(height: 1, color: FoodXColors.border.withAlpha(100)),
        const SizedBox(height: FoodXDimens.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Subtotal', style: Theme.of(context).textTheme.bodyMedium),
            Text(
              '₹${order.subtotal.toInt()}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        if (order.discount > 0) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Discount',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: FoodXColors.mint),
              ),
              Text(
                '-₹${order.discount.toInt()}',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: FoodXColors.mint),
              ),
            ],
          ),
        ],
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Delivery', style: Theme.of(context).textTheme.bodyMedium),
            Text(
              '₹${order.deliveryFee.toInt()}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: FoodXDimens.sm),
        Container(height: 1, color: FoodXColors.border.withAlpha(100)),
        const SizedBox(height: FoodXDimens.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              '₹${order.total.toInt()}',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: FoodXDimens.lg),
        Text(
          'Delivering to',
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Address ID: ${order.address}',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
        const SizedBox(height: FoodXDimens.md),
        Text(
          'Payment method',
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          order.paymentInformation,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildOrderItem(CartItem item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 32,
          child: Text(
            '${item.quantity} ×',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: FoodXColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.foodItem.name,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (item.selectedCustomizations.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.selectedCustomizations.join(', '),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: FoodXColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
        Text(
          '₹${(item.foodItem.price * item.quantity).toInt()}',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildViewOrderDetailsButton(Order order) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
          ),
          side: const BorderSide(color: FoodXColors.flame, width: 2),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderDetailsScreen(orderId: order.id),
            ),
          );
        },
        child: Text(
          'View Order Details',
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800, color: FoodXColors.flame),
        ),
      ),
    );
  }

  Widget _buildHelpAction() {
    return Center(
      child: TextButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Contact Support - Coming Soon')),
          );
        },
        child: Text(
          'Need help with your order?',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: FoodXColors.flame, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
