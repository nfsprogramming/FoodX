import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/mock_assets/mock_images.dart';
import '../../design_system/components/images/foodx_image.dart';
import '../../design_system/components/inputs/foodx_search.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../../design_system/components/buttons/foodx_favorite_button.dart';
import '../../models/restaurant.dart';
import '../../design_system/components/badges/foodx_badge.dart';
import '../restaurant/restaurant_details_screen.dart';
import '../../core/di.dart';
import '../tracking/tracking_screen.dart';
import '../explore/explore_screen.dart';

class HomeFeed extends StatelessWidget {
  const HomeFeed({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: RefreshIndicator(
        color: FoodXColors.flame,
        backgroundColor: Theme.of(context).colorScheme.surface,
        onRefresh: () async {
          await di.restaurantController.loadRestaurants();
          await di.userController.loadCurrentUser();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            // 1. Premium Header (Pinned)
            const _HomeHeader(),

            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: FoodXDimens.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Personalized Greeting & Premium Search
                      const _SearchSection(),

                      const _ActiveOrderSection(),

                      // 3. Hero Discovery (Editorial)
                      const _HeroDiscovery(),

                      // 4. Category Discovery
                      const _CategoryRail(),

                      // 5. Trending / Made for you
                      const _TrendingSection(),

                      // 6. Editorial Discovery ("Tonight's mood")
                      const _EditorialSection(),

                      // 7. Nearby Restaurants
                      const _NearbySection(),

                      // Bottom padding to avoid hiding behind bottom nav
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// HEADER
// ---------------------------------------------------------
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Theme.of(context).colorScheme.surface.withAlpha(240),
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: ListenableBuilder(
        listenable: di.userController,
        builder: (context, child) {
          final user = di.userController.currentUser;
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Location Dropdown
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Deliver to',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: FoodXColors.flame,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (!di.userController.isDetectingLocation) {
                        di.userController.detectLocation();
                      }
                    },
                    child: Row(
                      children: [
                        Text(
                          di.userController.currentLocation ??
                              (di
                                      .userController
                                      .selectedAddress
                                      ?.addressLine1 ??
                                  'Select Location'),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(width: 4),
                        if (di.userController.isDetectingLocation)
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else ...[
                          const Icon(
                            Icons.my_location,
                            size: 16,
                            color: FoodXColors.flame,
                          ),
                          const Icon(Icons.keyboard_arrow_down, size: 20),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              // Actions
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Notifications - Coming Soon'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                    child: ClipOval(
                      child: FoodXImage(
                        imageUrl: user?.avatarUrl ?? MockImages.userAvatar,
                        width: 36,
                        height: 36,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------
// SEARCH & GREETING
// ---------------------------------------------------------
class _SearchSection extends StatelessWidget {
  const _SearchSection();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: di.userController,
      builder: (context, _) {
        final time = DateTime.now().hour;
        final String greeting = time < 12
            ? 'Good morning'
            : time < 17
            ? 'Good afternoon'
            : 'Good evening';
        final user = di.userController.currentUser;
        final userName = user?.name.split(' ').first ?? 'Guest';

        return Padding(
          padding: const EdgeInsets.all(FoodXDimens.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting, $userName',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: FoodXDimens.lg),
              // We use the primitive Search from Phase 1
              const FoodXSearchBar(
                hintText: 'Search dishes, restaurants & cuisines',
              ),
              const SizedBox(height: FoodXDimens.md),
              // Contextual search prompts
              Row(
                children: [
                  _buildPrompt(context, 'Biryani'),
                  const SizedBox(width: 8),
                  _buildPrompt(context, 'Late-night'),
                  const SizedBox(width: 8),
                  _buildPrompt(context, 'Healthy'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPrompt(BuildContext context, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ExploreScreen(initialQuery: text)),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? FoodXColors.darkCard : FoodXColors.cloud,
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
      ),
    );
  }
}

class _ActiveOrderSection extends StatelessWidget {
  const _ActiveOrderSection();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: di.orderController,
      builder: (context, _) {
        final activeOrder = di.orderController.activeOrder;
        if (activeOrder == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FoodXDimens.lg,
            vertical: FoodXDimens.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Active Order',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: FoodXDimens.md),
              FoodXCard(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TrackingScreen(orderId: activeOrder.id),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: FoodXColors.mint.withAlpha(20),
                        borderRadius: BorderRadius.circular(
                          FoodXDimens.radiusSmall,
                        ),
                      ),
                      child: const Icon(
                        Icons.delivery_dining,
                        color: FoodXColors.mint,
                      ),
                    ),
                    const SizedBox(width: FoodXDimens.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order #${activeOrder.id.substring(0, 5)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Status: ${activeOrder.status.name.toUpperCase()}',
                            style: TextStyle(
                              color: FoodXColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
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
      },
    );
  }
}

// ---------------------------------------------------------
// HERO DISCOVERY
// ---------------------------------------------------------
class _HeroDiscovery extends StatelessWidget {
  const _HeroDiscovery();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FoodXDimens.lg,
        vertical: FoodXDimens.md,
      ),
      child: FoodXCard(
        padding: EdgeInsets.zero,
        onTap: () {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Action - Coming Soon')));
        },
        child: Container(
          height: 220,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                FoodXColors.tangerine.withAlpha(200),
                FoodXColors.flame.withAlpha(240),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // Simulated parallax food visual
              Positioned(
                right: -40,
                bottom: -40,
                child: Icon(
                  Icons.local_pizza,
                  size: 240,
                  color: FoodXColors.white.withAlpha(76),
                ),
              ),
              // Content overlay
              Padding(
                padding: const EdgeInsets.all(FoodXDimens.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const FoodXBadge(
                      text: 'WEEKEND CRAVINGS',
                      type: FoodXBadgeType.offer,
                    ),
                    const SizedBox(height: FoodXDimens.sm),
                    Text(
                      'Your next\nfavourite meal.',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: FoodXColors.white,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// CATEGORY RAIL
// ---------------------------------------------------------
class _CategoryRail extends StatelessWidget {
  const _CategoryRail();

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'icon': Icons.rice_bowl, 'name': 'Biryani'},
      {'icon': Icons.local_pizza, 'name': 'Pizza'},
      {'icon': Icons.lunch_dining, 'name': 'Burgers'},
      {'icon': Icons.ramen_dining, 'name': 'Asian'},
      {'icon': Icons.icecream, 'name': 'Desserts'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: FoodXDimens.lg),
        SizedBox(
          height: 100,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return _buildCategoryItem(context, categories[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    Map<String, dynamic> category,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: FoodXDimens.md),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ExploreScreen(initialQuery: category['name'] as String),
            ),
          );
        },
        borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isDark ? FoodXColors.darkCard : FoodXColors.cloud,
                borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
              ),
              child: Icon(category['icon'], color: FoodXColors.flame, size: 28),
            ),
            const SizedBox(height: FoodXDimens.sm),
            Text(
              category['name'],
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// TRENDING / RESTAURANT CARDS
// ---------------------------------------------------------
class _TrendingSection extends StatelessWidget {
  const _TrendingSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(FoodXDimens.lg),
          child: Text(
            'Trending near you',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        SizedBox(
          height: 260,
          child: ListenableBuilder(
            listenable: di.restaurantController,
            builder: (context, _) {
              final isLoading = di.restaurantController.isLoading;
              final restaurants = di.restaurantController.trending;

              if (isLoading && restaurants.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (restaurants.isEmpty) {
                return const Center(
                  child: Text("No trending restaurants found"),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: restaurants.length,
                itemBuilder: (context, index) {
                  final restaurant = restaurants[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: FoodXDimens.md),
                    child: _RestaurantCard(
                      id: restaurant.id,
                      name: restaurant.name,
                      tags: restaurant.cuisine,
                      rating: restaurant.rating.toString(),
                      time: restaurant.deliveryTime,
                      price: restaurant.priceRange,
                      width: 240,
                      imageUrl: restaurant.imageUrl,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------
// EDITORIAL SECTION
// ---------------------------------------------------------
class _EditorialSection extends StatelessWidget {
  const _EditorialSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: FoodXDimens.lg,
            top: FoodXDimens.xl,
            right: FoodXDimens.lg,
            bottom: FoodXDimens.md,
          ),
          child: Text(
            "Tonight's mood",
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        SizedBox(
          height: 140,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildEditorialTile(
                context,
                'Comfort Food',
                FoodXColors.mint.withAlpha(20),
              ),
              const SizedBox(width: FoodXDimens.md),
              _buildEditorialTile(
                context,
                'Something Spicy',
                FoodXColors.tangerine.withAlpha(20),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEditorialTile(
    BuildContext context,
    String title,
    Color bgColor,
  ) {
    return FoodXCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ExploreScreen(initialQuery: title)),
        );
      },
      padding: const EdgeInsets.all(FoodXDimens.lg),
      child: Container(
        width: 160,
        decoration: BoxDecoration(color: bgColor),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// NEARBY SECTION
// ---------------------------------------------------------
class _NearbySection extends StatelessWidget {
  const _NearbySection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(FoodXDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Around you',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: FoodXDimens.md),
          ListenableBuilder(
            listenable: di.restaurantController,
            builder: (context, _) {
              final isLoading = di.restaurantController.isLoading;
              final restaurants = di.restaurantController.nearby;

              if (isLoading && restaurants.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (restaurants.isEmpty) {
                return const Center(child: Text('No nearby restaurants'));
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: restaurants.length,
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  final restaurant = restaurants[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: FoodXDimens.md),
                    child: _RestaurantCard(
                      id: restaurant.id,
                      name: restaurant.name,
                      tags: restaurant.cuisine,
                      rating: restaurant.rating.toString(),
                      time: restaurant.deliveryTime,
                      price: restaurant.priceRange,
                      width: double.infinity,
                      isVertical: true,
                      imageUrl: restaurant.imageUrl,
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// PREMIUM RESTAURANT CARD PRIMITIVE
// ---------------------------------------------------------
class _RestaurantCard extends StatelessWidget {
  final String id;
  final String name;
  final String tags;
  final String rating;
  final String time;
  final String price;
  final double width;
  final bool isVertical;
  final String? imageUrl;

  const _RestaurantCard({
    required this.id,
    required this.name,
    required this.tags,
    required this.rating,
    required this.time,
    required this.price,
    required this.width,
    this.isVertical = false,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return FoodXCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RestaurantDetailsScreen(restaurantId: id),
          ),
        );
      },
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Area
            Stack(
              children: [
                FoodXImage(
                  heroTag: 'restaurant-$id',
                  imageUrl:
                      imageUrl ??
                      (name == 'The Bowl House'
                          ? MockImages.restaurantBowlHouse
                          : (name == 'Urban Spatula'
                                ? MockImages.restaurantUrbanSpatula
                                : MockImages.fallbackRestaurant)),
                  fallbackUrl: MockImages.fallbackRestaurant,
                  height: isVertical ? 180 : 140,
                  width: double.infinity,
                  useGradientOverlay: true,
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: FoodXFavoriteButton(
                    restaurant: Restaurant(
                      id: id,
                      name: name,
                      imageUrl: imageUrl ?? MockImages.fallbackRestaurant,
                      cuisine: tags,
                      rating: double.tryParse(rating) ?? 4.0,
                      reviewCount: 0,
                      deliveryTime: time,
                      distance: '2 km',
                      priceRange: price,
                      isOpen: true,
                      offers: [],
                      categories: [tags],
                      menu: [],
                    ),
                    size: 16,
                    padding: const EdgeInsets.all(6),
                  ),
                ),
              ],
            ),
            // Details Area
            Padding(
              padding: const EdgeInsets.all(FoodXDimens.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tags,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: FoodXColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 14,
                        color: FoodXColors.tangerine,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        rating,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '·',
                        style: TextStyle(color: FoodXColors.textSecondary),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.schedule,
                        size: 14,
                        color: FoodXColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        time,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: FoodXColors.textSecondary),
                      ),
                      const Spacer(),
                      Text(
                        price,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: FoodXColors.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
