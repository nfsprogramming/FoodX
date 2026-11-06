import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../design_system/components/images/foodx_image.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../../design_system/components/buttons/foodx_favorite_button.dart';
import '../../models/restaurant.dart';
import '../../models/food_item.dart';
import '../../core/di.dart';
import '../restaurant/restaurant_details_screen.dart';
import '../restaurant/food_details_screen.dart';
import '../explore/explore_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: di.favoritesController,
      builder: (context, _) {
        final hasRestaurants =
            di.favoritesController.favoriteRestaurants.isNotEmpty;
        final hasDishes = di.favoritesController.favoriteFoods.isNotEmpty;
        final hasFavorites = hasRestaurants || hasDishes;

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.surface,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Favorites',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(
                  'Your saved cravings',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: FoodXColors.textSecondary),
                ),
              ],
            ),
            bottom: hasFavorites
                ? TabBar(
                    controller: _tabController,
                    indicatorColor: FoodXColors.flame,
                    indicatorWeight: 3,
                    labelColor: FoodXColors.flame,
                    unselectedLabelColor: FoodXColors.textSecondary,
                    labelStyle: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                    tabs: const [
                      Tab(text: 'Restaurants'),
                      Tab(text: 'Dishes'),
                    ],
                  )
                : null,
          ),
          body: !hasFavorites
              ? _buildEmptyState()
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildRestaurantsGrid(
                      di.favoritesController.favoriteRestaurants,
                    ),
                    _buildDishesGrid(di.favoritesController.favoriteFoods),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FoodXDimens.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: FoodXColors.cloud,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.favorite_border,
                  size: 40,
                  color: FoodXColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: FoodXDimens.xl),
            Text(
              'Save what makes you hungry',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: FoodXDimens.sm),
            Text(
              'Tap the heart on restaurants and dishes you want to come back to.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: FoodXColors.textSecondary),
            ),
            const SizedBox(height: FoodXDimens.xl),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ExploreScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: FoodXColors.flame,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(FoodXDimens.radiusLarge),
                ),
              ),
              child: const Text(
                'Explore Food',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantsGrid(List<Restaurant> restaurants) {
    if (restaurants.isEmpty) {
      return Center(
        child: Text(
          'No favorite restaurants yet.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 800
            ? 3
            : (constraints.maxWidth > 600 ? 2 : 1);

        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(
            left: FoodXDimens.lg,
            right: FoodXDimens.lg,
            top: FoodXDimens.lg,
            bottom: 120, // Bottom nav spacing
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 1.4,
            crossAxisSpacing: FoodXDimens.md,
            mainAxisSpacing: FoodXDimens.md,
          ),
          itemCount: restaurants.length,
          itemBuilder: (context, index) {
            return _buildRestaurantFavoriteCard(restaurants[index]);
          },
        );
      },
    );
  }

  Widget _buildDishesGrid(List<FoodItem> dishes) {
    if (dishes.isEmpty) {
      return Center(
        child: Text(
          'No favorite dishes yet.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 800
            ? 4
            : (constraints.maxWidth > 600 ? 3 : 2);

        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(
            left: FoodXDimens.lg,
            right: FoodXDimens.lg,
            top: FoodXDimens.lg,
            bottom: 120, // Bottom nav spacing
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.85,
            crossAxisSpacing: FoodXDimens.md,
            mainAxisSpacing: FoodXDimens.md,
          ),
          itemCount: dishes.length,
          itemBuilder: (context, index) {
            return _buildDishFavoriteCard(dishes[index]);
          },
        );
      },
    );
  }

  Widget _buildRestaurantFavoriteCard(Restaurant r) {
    return FoodXCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RestaurantDetailsScreen(restaurantId: r.id),
          ),
        );
      },
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: FoodXImage(
                  heroTag: 'restaurant-${r.id}',
                  imageUrl: r.imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(FoodXDimens.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        r.name,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 14,
                            color: FoodXColors.tangerine,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${r.rating}',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '• ${r.categories.isNotEmpty ? r.categories.first : ""}',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: FoodXColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 8,
            right: 8,
            child: FoodXFavoriteButton(restaurant: r),
          ),
        ],
      ),
    );
  }

  Widget _buildDishFavoriteCard(FoodItem f) {
    final restaurants = di.restaurantController.restaurants;
    final r = restaurants.isNotEmpty
        ? restaurants.firstWhere(
            (r) => r.id == f.restaurantId,
            orElse: () => restaurants.first,
          )
        : null;

    return FoodXCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                FoodDetailsScreen(foodItem: f, heroTag: 'food-${f.id}'),
          ),
        );
      },
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: FoodXImage(
                  heroTag: 'food-${f.id}',
                  imageUrl: f.imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(FoodXDimens.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.name,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            r?.name ?? '',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: FoodXColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '₹${f.price}',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: FoodXColors.flame,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(top: 4, right: 4, child: FoodXFavoriteButton(foodItem: f)),
        ],
      ),
    );
  }
}
