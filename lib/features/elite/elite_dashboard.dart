import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/shadows.dart';
import '../../core/mock_assets/mock_images.dart';
import '../../design_system/components/images/foodx_image.dart';
import '../restaurant/restaurant_details_screen.dart';

class EliteDashboard extends StatefulWidget {
  const EliteDashboard({super.key});

  @override
  State<EliteDashboard> createState() => _EliteDashboardState();
}

class _EliteDashboardState extends State<EliteDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: FoodXMotion.cinematic,
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoodXColors.eliteBlack,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            _buildEliteHeader(),
            _buildEliteExclusiveOffers(),
            _buildEliteRestaurants(),
          ],
        ),
      ),
    );
  }

  Widget _buildEliteHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(FoodXDimens.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: FoodXColors.eliteSurface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: FoodXColors.champagneGold,
                      size: 18,
                    ),
                  ),
                ),
                const Icon(
                  Icons.stars,
                  color: FoodXColors.champagneGold,
                  size: 28,
                ),
              ],
            ),
            const SizedBox(height: FoodXDimens.xl),
            FadeTransition(
              opacity: _entranceController,
              child: SlideTransition(
                position:
                    Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: _entranceController,
                        curve: FoodXMotion.easeOut,
                      ),
                    ),
                child: const Text(
                  'FOODX ELITE',
                  style: TextStyle(
                    color: FoodXColors.champagneGold,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            FadeTransition(
              opacity: _entranceController,
              child: SlideTransition(
                position:
                    Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: _entranceController,
                        curve: FoodXMotion.easeOut,
                      ),
                    ),
                child: const Text(
                  'Curated Fine Dining',
                  style: TextStyle(
                    color: FoodXColors.warmWhite,
                    fontSize: 32,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEliteExclusiveOffers() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _entranceController,
        child: Container(
          height: 220,
          margin: const EdgeInsets.symmetric(vertical: FoodXDimens.md),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
            physics: const BouncingScrollPhysics(),
            children: [
              _EliteOfferCard(
                title: 'Omakase Experience',
                subtitle: 'Exclusive seating for Elite members',
                imageUrl: MockImages.categoryComfortFood,
              ),
              const SizedBox(width: FoodXDimens.md),
              _EliteOfferCard(
                title: 'Truffle Season',
                subtitle: 'Early access to seasonal menus',
                imageUrl: MockImages.fallbackFood,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEliteRestaurants() {
    return SliverPadding(
      padding: const EdgeInsets.all(FoodXDimens.lg),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          return FadeTransition(
            opacity: _entranceController,
            child: Padding(
              padding: const EdgeInsets.only(bottom: FoodXDimens.lg),
              child: _EliteRestaurantCard(
                id: 'elite_\$index',
                name: index == 0 ? 'Le Bernardin' : 'Masa',
                cuisine: index == 0 ? 'French Seafood' : 'Japanese Sushi',
                imageUrl: index == 0
                    ? MockImages.restaurantBowlHouse
                    : MockImages.restaurantUrbanSpatula,
              ),
            ),
          );
        }, childCount: 2),
      ),
    );
  }
}

class _EliteOfferCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;

  const _EliteOfferCard({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: FoodXColors.eliteSurface,
        borderRadius: BorderRadius.circular(FoodXDimens.radiusLarge),
        boxShadow: FoodXShadows.elite,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FoodXImage(imageUrl: imageUrl, useGradientOverlay: true),
          Padding(
            padding: const EdgeInsets.all(FoodXDimens.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: FoodXColors.warmWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: FoodXColors.champagneGold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EliteRestaurantCard extends StatelessWidget {
  final String id;
  final String name;
  final String cuisine;
  final String imageUrl;

  const _EliteRestaurantCard({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                RestaurantDetailsScreen(restaurantId: id, isElite: true),
          ),
        );
      },
      child: Container(
        height: 180,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: FoodXColors.deepCharcoal,
          borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
          boxShadow: FoodXShadows.elite,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 140,
              height: double.infinity,
              child: FoodXImage(imageUrl: imageUrl),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(FoodXDimens.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: FoodXColors.warmWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cuisine,
                      style: const TextStyle(
                        color: FoodXColors.mutedIvory,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: FoodXColors.champagneGold,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          '4.9 Elite',
                          style: TextStyle(
                            color: FoodXColors.champagneGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }
}
