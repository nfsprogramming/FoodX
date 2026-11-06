import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../design_system/components/images/foodx_image.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../../core/di.dart';
import '../cart/cart_screen.dart';
import 'food_details_screen.dart';
import '../../models/food_item.dart';
import '../../design_system/components/buttons/foodx_favorite_button.dart';
import '../../design_system/components/buttons/foodx_quantity_control.dart';
import '../explore/explore_screen.dart';

class RestaurantDetailsScreen extends StatefulWidget {
  final String restaurantId;
  final bool isElite;

  const RestaurantDetailsScreen({
    super.key,
    this.restaurantId = '1',
    this.isElite = false,
  });

  @override
  State<RestaurantDetailsScreen> createState() =>
      _RestaurantDetailsScreenState();
}

class _RestaurantDetailsScreenState extends State<RestaurantDetailsScreen> {
  // We'll show categories dynamically from the menu or fallback
  List<String> get _categories {
    final restaurants = di.restaurantController.restaurants;
    if (restaurants.isEmpty) return ['Recommended'];
    final r = restaurants.firstWhere(
      (r) => r.id == widget.restaurantId,
      orElse: () => restaurants.first,
    );
    final cats = r.menu.map((m) => m.category).toSet().toList();
    if (cats.isEmpty) {
      return ['Recommended', 'Starters', 'Main Course', 'Desserts'];
    }
    return cats;
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isElite
        ? FoodXColors.eliteBlack
        : Theme.of(context).colorScheme.surface;

    return Scaffold(
      backgroundColor: bgColor,
      body: DefaultTabController(
        length: _categories.length,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: FoodXDimens.maxContentWidth,
            ),
            child: NestedScrollView(
              physics: const BouncingScrollPhysics(),
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  _buildHero(context),
                  _buildRestaurantInfo(context),
                  _buildOfferArea(context),
                  _buildStickyTabBar(context),
                ];
              },
              body: TabBarView(
                physics: const BouncingScrollPhysics(),
                children: _categories
                    .map((category) => _buildMenuSection(category))
                    .toList(),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildStickyCartFooter(),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. RESTAURANT HERO
  // ---------------------------------------------------------------------------
  Widget _buildHero(BuildContext context) {
    final restaurants = di.restaurantController.restaurants;
    final r = restaurants.isNotEmpty
        ? restaurants.firstWhere(
            (r) => r.id == widget.restaurantId,
            orElse: () => restaurants.first,
          )
        : null;

    return SliverAppBar(
      expandedHeight: 240.0,
      pinned: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withAlpha(200),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      actions: [
        _buildHeroActionButton(
          context,
          Icons.search,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExploreScreen()),
            );
          },
        ),
        _buildHeroActionButton(
          context,
          Icons.share_outlined,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share - Coming Soon')),
            );
          },
        ),
        if (r != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: FoodXFavoriteButton(restaurant: r),
          ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: r != null
            ? FoodXImage(
                imageUrl: r.imageUrl,
                height: 240,
                width: double.infinity,
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildHeroActionButton(
    BuildContext context,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withAlpha(200),
          shape: BoxShape.circle,
        ),
        child: IconButton(icon: Icon(icon), onPressed: onTap),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. RESTAURANT INFO & TRUST
  // ---------------------------------------------------------------------------
  Widget _buildRestaurantInfo(BuildContext context) {
    final restaurants = di.restaurantController.restaurants;
    if (restaurants.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    final r = restaurants.firstWhere(
      (r) => r.id == widget.restaurantId,
      orElse: () => restaurants.first,
    );

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(FoodXDimens.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              r.name,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: widget.isElite ? FoodXColors.champagneGold : null,
              ),
            ),
            const SizedBox(height: FoodXDimens.xs),
            Text(
              r.cuisine,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: widget.isElite
                    ? FoodXColors.mutedIvory
                    : FoodXColors.textSecondary,
              ),
            ),
            const SizedBox(height: FoodXDimens.md),
            // Trust Row
            Row(
              children: [
                _buildTrustItem(
                  context,
                  Icons.star,
                  r.rating.toString(),
                  '${r.reviewCount}+ ratings',
                  FoodXColors.success,
                ),
                _buildDivider(),
                _buildTrustItem(
                  context,
                  Icons.schedule,
                  r.deliveryTime,
                  'Delivery',
                  FoodXColors.textPrimaryLight,
                ),
                _buildDivider(),
                _buildTrustItem(
                  context,
                  Icons.location_on,
                  r.distance,
                  'Distance',
                  FoodXColors.textPrimaryLight,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrustItem(
    BuildContext context,
    IconData icon,
    String value,
    String subtitle,
    Color iconColor,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valColor = isDark ? FoodXColors.white : FoodXColors.textPrimaryLight;

    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w800, color: valColor),
            ),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: FoodXColors.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.md),
      child: Container(height: 24, width: 1, color: FoodXColors.border),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. OFFER AREA
  // ---------------------------------------------------------------------------
  Widget _buildOfferArea(BuildContext context) {
    final restaurants = di.restaurantController.restaurants;
    final r = restaurants.isNotEmpty
        ? restaurants.firstWhere(
            (r) => r.id == widget.restaurantId,
            orElse: () => restaurants.first,
          )
        : null;

    if (r == null || r.offers.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
        child: FoodXCard(
          onTap: () {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Info - Coming Soon')));
          },
          padding: const EdgeInsets.all(FoodXDimens.md),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: FoodXColors.flame.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_offer,
                  color: FoodXColors.flame,
                  size: 20,
                ),
              ),
              const SizedBox(width: FoodXDimens.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.offers.first,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: FoodXColors.flame,
                    ),
                  ),
                  Text(
                    'Use code FOODX',
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: FoodXColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. STICKY MENU NAVIGATION
  // ---------------------------------------------------------------------------
  Widget _buildStickyTabBar(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _StickyTabBarDelegate(
        TabBar(
          isScrollable: true,
          indicatorColor: FoodXColors.flame,
          labelColor: FoodXColors.flame,
          unselectedLabelColor: FoodXColors.textSecondary,
          labelStyle: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
          unselectedLabelStyle: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w600),
          dividerColor: FoodXColors.border,
          tabs: _categories.map((c) => Tab(text: c)).toList(),
        ),
        Theme.of(context).colorScheme.surface,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. MENU SECTIONS & FOOD CARDS
  // ---------------------------------------------------------------------------
  Widget _buildMenuSection(String category) {
    final restaurants = di.restaurantController.restaurants;
    final r = restaurants.isNotEmpty
        ? restaurants.firstWhere(
            (r) => r.id == widget.restaurantId,
            orElse: () => restaurants.first,
          )
        : null;
    final items = r != null && r.menu.isNotEmpty
        ? r.menu.where((m) => m.category == category).toList()
        : <dynamic>[];

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      key: PageStorageKey(category),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            FoodXDimens.lg,
            FoodXDimens.xl,
            FoodXDimens.lg,
            FoodXDimens.md,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              category,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              if (items.isEmpty) {
                return const SizedBox.shrink();
              }
              final item = items[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: FoodXDimens.lg),
                child: _FoodItemCard(
                  foodItem: item,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FoodDetailsScreen(
                          foodItem: item,
                          heroTag: 'food-${item.id}',
                        ),
                      ),
                    );
                  },
                ),
              );
            }, childCount: items.isEmpty ? 3 : items.length),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 6. STICKY CART FOOTER (Optional/Hidden if cart is empty)
  // ---------------------------------------------------------------------------
  Widget _buildStickyCartFooter() {
    return ListenableBuilder(
      listenable: di.cartController,
      builder: (context, _) {
        if (di.cartController.items.isEmpty) {
          return const SizedBox.shrink();
        }

        final itemCount = di.cartController.items.fold(
          0,
          (sum, i) => sum + i.quantity,
        );
        final totalStr = di.cartController.total.toStringAsFixed(0);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(FoodXDimens.md),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
              },
              borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
                decoration: BoxDecoration(
                  color: FoodXColors.flame,
                  borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$itemCount Item${itemCount > 1 ? 's' : ''} | ₹$totalStr',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'View Cart',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// STICKY TAB BAR DELEGATE
// -----------------------------------------------------------------------------
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color backgroundColor;

  _StickyTabBarDelegate(this.tabBar, this.backgroundColor);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: backgroundColor, child: tabBar);
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return tabBar != oldDelegate.tabBar ||
        backgroundColor != oldDelegate.backgroundColor;
  }
}

// -----------------------------------------------------------------------------
// PREMIUM FOOD CARD
// -----------------------------------------------------------------------------
class _FoodItemCard extends StatelessWidget {
  final FoodItem foodItem;
  final VoidCallback onTap;

  const _FoodItemCard({required this.foodItem, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lens,
                  size: 12,
                  color:
                      foodItem.dietaryInformation.toLowerCase().contains(
                            'veg',
                          ) &&
                          !foodItem.dietaryInformation.toLowerCase().contains(
                            'non-veg',
                          )
                      ? FoodXColors.success
                      : FoodXColors.error,
                ), // Dietary indicator
                const SizedBox(height: 4),
                Text(
                  foodItem.name,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  foodItem.description,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: FoodXColors.textSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${foodItem.price.toInt()}',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          const SizedBox(width: FoodXDimens.md),
          // Image & Add Button
          SizedBox(
            width: 110,
            child: Column(
              children: [
                FoodXImage(
                  imageUrl: foodItem.imageUrl,
                  height: 110,
                  width: 110,
                ),
                const SizedBox(height: 8),
                _AddQuantityButton(foodItem: foodItem),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// ADD BUTTON INTERACTION
// -----------------------------------------------------------------------------
class _AddQuantityButton extends StatelessWidget {
  final FoodItem foodItem;

  const _AddQuantityButton({required this.foodItem});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: di.cartController,
      builder: (context, _) {
        final cartItems = di.cartController.items
            .where((i) => i.foodItem.id == foodItem.id)
            .toList();
        final totalQuantity = cartItems.fold(0, (sum, i) => sum + i.quantity);

        if (totalQuantity == 0) {
          return InkWell(
            onTap: () {
              di.cartController.addItem(foodItem);
            },
            borderRadius: BorderRadius.circular(FoodXDimens.radiusPill),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: FoodXColors.flame.withAlpha(20),
                border: Border.all(color: FoodXColors.flame.withAlpha(50)),
                borderRadius: BorderRadius.circular(FoodXDimens.radiusPill),
              ),
              child: const Center(
                child: Text(
                  '+ Add',
                  style: TextStyle(
                    color: FoodXColors.flame,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }

        return FoodXQuantityControl(
          quantity: totalQuantity,
          onDecrement: () {
            // Decrease from the first configuration found
            if (cartItems.isNotEmpty) {
              di.cartController.decreaseQuantity(cartItems.first);
            }
          },
          onIncrement: () {
            // For simple generic add logic, add the exact same as first or just new generic one.
            if (cartItems.isNotEmpty) {
              di.cartController.increaseQuantity(cartItems.first);
            } else {
              di.cartController.addItem(foodItem);
            }
          },
          style: FoodXQuantityControlStyle.pill,
        );
      },
    );
  }
}
