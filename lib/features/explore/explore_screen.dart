import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/mock_assets/mock_images.dart';
import '../../design_system/components/images/foodx_image.dart';
import '../../design_system/components/inputs/foodx_search.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../../design_system/components/buttons/foodx_favorite_button.dart';
import '../../models/restaurant.dart';
import '../../models/food_item.dart';
import '../../core/di.dart';
import '../restaurant/restaurant_details_screen.dart';
import '../restaurant/food_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  final String? initialQuery;

  const ExploreScreen({super.key, this.initialQuery});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';
  bool _isFocused = false;
  bool _showResults = false;

  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 0.985,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _opacityAnim = Tween<double>(
      begin: 1.0,
      end: 0.92,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _searchFocus.addListener(_onFocusChange);

    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _query = widget.initialQuery!;
      _searchController.text = _query;
      _showResults = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        di.searchController.search(_query);
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchFocus.removeListener(_onFocusChange);
    _searchFocus.dispose();
    _searchController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _searchFocus.hasFocus;
    });
    if (_isFocused) {
      _animController.forward();
    } else {
      if (_query.isEmpty) {
        _animController.reverse();
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value.trim();
    });

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (_query.isNotEmpty) {
        setState(() {
          _showResults = true;
        });
        di.searchController.search(_query);
      } else {
        setState(() {
          _showResults = false;
        });
        di.searchController.clearSearch();
      }
    });
  }

  void _onSearchSubmitted(String value) {
    if (value.trim().isNotEmpty) {
      _onSearchChanged(value);
      _searchFocus.unfocus();
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
    _searchFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.of(context).disableAnimations;

    return PopScope(
      canPop: !_isFocused && _query.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (_isFocused) {
            _searchFocus.unfocus();
          } else if (_query.isNotEmpty) {
            _searchController.clear();
            _onSearchChanged('');
          }
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. Pinned Search Header
            SliverAppBar(
              pinned: true,
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: Theme.of(context).colorScheme.surface
                  .withValues(alpha: 0.95),
              toolbarHeight: 120, // Enough space for title and search bar
              flexibleSpace: FlexibleSpaceBar(
                background: AnimatedBuilder(
                  animation: _animController,
                  builder: (context, child) {
                    final hPad = disableAnimations
                        ? FoodXDimens.lg
                        : Tween<double>(
                            begin: FoodXDimens.lg,
                            end: FoodXDimens.sm,
                          ).evaluate(_animController);

                    return Padding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        FoodXDimens.xxl,
                        hPad,
                        0,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!_isFocused && !_showResults) ...[
                            Text(
                              'Explore',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Find your next craving.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: FoodXColors.textSecondary),
                            ),
                            const SizedBox(height: FoodXDimens.md),
                          ],
                          // Search Bar
                          FoodXSearchBar(
                            controller: _searchController,
                            focusNode: _searchFocus,
                            hintText: 'Search dishes, restaurants & cuisines',
                            prefixIcon: (_isFocused || _query.isNotEmpty)
                                ? IconButton(
                                    icon: const Icon(Icons.arrow_back),
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                    onPressed: () {
                                      _searchFocus.unfocus();
                                      if (_query.isNotEmpty) {
                                        _searchController.clear();
                                        _onSearchChanged('');
                                      }
                                    },
                                  )
                                : null,
                            onChanged: _onSearchChanged,
                            onSubmitted: _onSearchSubmitted,
                            onClear: _query.isNotEmpty ? _clearSearch : null,
                          ),
                          const SizedBox(height: FoodXDimens.md),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            // Content Wrapper for max width
            SliverToBoxAdapter(
              child: AnimatedBuilder(
                animation: _animController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: disableAnimations ? 1.0 : _scaleAnim.value,
                    child: Opacity(
                      opacity: disableAnimations ? 1.0 : _opacityAnim.value,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: FoodXDimens.maxContentWidth,
                          ),
                          child: _buildContent(),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: Alignment.topCenter,
        children: <Widget>[...previousChildren, ?currentChild],
      ),
      child: _showResults
          ? KeyedSubtree(key: const ValueKey('results'), child: _buildResults())
          : KeyedSubtree(
              key: const ValueKey('idle'),
              child: _buildIdleDiscovery(),
            ),
    );
  }

  // ---------------------------------------------------------------------------
  // IDLE DISCOVERY STATE
  // ---------------------------------------------------------------------------
  Widget _buildIdleDiscovery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRecentSearches(),
        _buildTrendingSearches(),
        _buildCravingDiscovery(),
        _buildVisualDiscovery(),
        const SizedBox(height: 120),
      ],
    );
  }

  Widget _buildRecentSearches() {
    return ListenableBuilder(
      listenable: di.searchController,
      builder: (context, _) {
        final recent = di.searchController.recentSearches;
        if (recent.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FoodXDimens.lg,
            vertical: FoodXDimens.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  InkWell(
                    onTap: () => di.searchController.clearRecentSearches(),
                    child: Text(
                      'Clear all',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: FoodXColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FoodXDimens.sm),
              ...recent.map(
                (query) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.history,
                    color: FoodXColors.textSecondary,
                    size: 22,
                  ),
                  title: Text(
                    query,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: FoodXColors.textSecondary,
                      size: 18,
                    ),
                    onPressed: () =>
                        di.searchController.removeRecentSearch(query),
                  ),
                  onTap: () {
                    _searchController.text = query;
                    _onSearchSubmitted(query);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrendingSearches() {
    final trending = ['Biryani', 'Pizza', 'Burgers', 'Desserts', 'Shawarma'];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FoodXDimens.lg,
        vertical: FoodXDimens.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trending now',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: FoodXDimens.md),
          Wrap(
            spacing: 8.0,
            runSpacing: 12.0,
            children: trending.map((item) {
              return InkWell(
                onTap: () {
                  _searchController.text = item;
                  _onSearchSubmitted(item);
                },
                borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? FoodXColors.darkCard : FoodXColors.cloud,
                    borderRadius: BorderRadius.circular(
                      FoodXDimens.radiusMedium,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.trending_up,
                        size: 16,
                        color: FoodXColors.flame,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCravingDiscovery() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FoodXDimens.lg,
        vertical: FoodXDimens.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What are you in the mood for?',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: FoodXDimens.md),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.5,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            padding: EdgeInsets.zero,
            children: [
              _buildCravingCard(
                'Something spicy',
                FoodXColors.flame.withAlpha(20),
                FoodXColors.flame,
              ),
              _buildCravingCard(
                'Comfort food',
                FoodXColors.mint.withAlpha(20),
                FoodXColors.mint,
              ),
              _buildCravingCard(
                'Quick bite',
                FoodXColors.tangerine.withAlpha(20),
                FoodXColors.tangerine,
              ),
              _buildCravingCard(
                'Healthy',
                FoodXColors.success.withAlpha(20),
                FoodXColors.success,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCravingCard(String title, Color bgColor, Color textColor) {
    return FoodXCard(
      onTap: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Action - Coming Soon')));
      },
      padding: const EdgeInsets.all(FoodXDimens.md),
      child: Container(
        decoration: BoxDecoration(color: bgColor),
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800, color: textColor),
        ),
      ),
    );
  }

  Widget _buildVisualDiscovery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(FoodXDimens.lg),
          child: Text(
            "Tonight's picks",
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: 3,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: FoodXDimens.md),
                child: FoodXCard(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Action - Coming Soon')),
                    );
                  },
                  padding: EdgeInsets.zero,
                  child: Container(
                    width: 280,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? FoodXColors.border.withAlpha(20)
                          : FoodXColors.cloud,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FoodXImage(
                          imageUrl: MockImages.categoryPizza,
                          height: 120,
                          width: double.infinity,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(FoodXDimens.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Midnight Shawarma',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'The Grill House · 25 min',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: FoodXColors.textSecondary,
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
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // RESULTS STATE
  // ---------------------------------------------------------------------------
  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filters & Sorting
        _buildFilters(),

        Padding(
          padding: const EdgeInsets.all(FoodXDimens.lg),
          child: Text(
            'Search results for "$_query"',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),

        // Result List
        ListenableBuilder(
          listenable: di.searchController,
          builder: (context, _) {
            final isLoading = di.searchController.isLoading;
            final error = di.searchController.error;
            final results = di.searchController.restaurantResults;
            final foodResults = di.searchController.foodResults;

            if (isLoading) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: FoodXColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Couldn\'t complete the search',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        error,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: FoodXColors.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: () => di.searchController.search(_query),
                        child: const Text(
                          'Try again',
                          style: TextStyle(
                            color: FoodXColors.flame,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (results.isEmpty && foodResults.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: FoodXColors.textSecondary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nothing tasty came up.',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try another craving or cuisine.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: FoodXColors.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed: _clearSearch,
                        child: const Text(
                          'Clear Search',
                          style: TextStyle(
                            color: FoodXColors.flame,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
              children: [
                if (results.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: FoodXDimens.sm),
                    child: Text(
                      'Restaurants',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...results.map((restaurant) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: FoodXDimens.md),
                      child: _ResultCard(
                        id: restaurant.id,
                        title: restaurant.name,
                        tags: restaurant.cuisine,
                        rating: restaurant.rating.toString(),
                        time: restaurant.deliveryTime,
                        price: restaurant.priceRange,
                        imageUrl: restaurant.imageUrl,
                        isRestaurant: true,
                        restaurant: restaurant,
                      ),
                    );
                  }),
                ],
                if (foodResults.isNotEmpty) ...[
                  if (results.isNotEmpty)
                    const SizedBox(height: FoodXDimens.lg),
                  Padding(
                    padding: const EdgeInsets.only(bottom: FoodXDimens.sm),
                    child: Text(
                      'Dishes',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...foodResults.map((food) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: FoodXDimens.md),
                      child: _ResultCard(
                        id: food.id,
                        title: food.name,
                        tags: food.description,
                        rating: '4.5', // Mock
                        time: '15-20 min', // Mock
                        price: '₹${food.price.toInt()}',
                        imageUrl: food.imageUrl,
                        isRestaurant: false,
                        foodItem: food,
                      ),
                    );
                  }),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 120),
      ],
    );
  }

  Widget _buildFilters() {
    final filters = [
      'Rating 4.0+',
      'Under 30 min',
      'Price ₹₹',
      'Offers',
      'Veg',
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 48,
      child: ListenableBuilder(
        listenable: di.searchController,
        builder: (context, _) {
          final activeFilters = di.searchController.activeFilters;
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: filters.length + 1, // +1 for the settings icon
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(right: FoodXDimens.sm),
                  child: IconButton(
                    icon: const Icon(Icons.tune),
                    onPressed: () => _showFilterSheet(context),
                    style: IconButton.styleFrom(
                      backgroundColor: activeFilters.isNotEmpty
                          ? FoodXColors.flame
                          : (isDark ? FoodXColors.darkCard : FoodXColors.cloud),
                      foregroundColor: activeFilters.isNotEmpty
                          ? FoodXColors.white
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          FoodXDimens.radiusSmall,
                        ),
                      ),
                    ),
                  ),
                );
              }
              final filter = filters[index - 1];
              final isActive = activeFilters.contains(filter);
              return Padding(
                padding: const EdgeInsets.only(
                  right: FoodXDimens.sm,
                  top: 4,
                  bottom: 4,
                ),
                child: InkWell(
                  onTap: () {
                    di.searchController.toggleFilter(filter);
                  },
                  borderRadius: BorderRadius.circular(FoodXDimens.radiusPill),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isActive
                          ? FoodXColors.flame.withAlpha(20)
                          : Colors.transparent,
                      border: Border.all(
                        color: isActive
                            ? FoodXColors.flame
                            : FoodXColors.border,
                      ),
                      borderRadius: BorderRadius.circular(
                        FoodXDimens.radiusPill,
                      ),
                    ),
                    child: Text(
                      filter,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isActive ? FoodXColors.flame : null,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(FoodXDimens.radiusLarge),
        ),
      ),
      builder: (context) => const _FilterBottomSheet(),
    );
  }
}

// -----------------------------------------------------------------------------
// RESULT CARD COMPONENT
// -----------------------------------------------------------------------------
class _ResultCard extends StatelessWidget {
  final String id;
  final String title;
  final String tags;
  final String rating;
  final String time;
  final String price;
  final String imageUrl;
  final bool isRestaurant;
  final Restaurant? restaurant;
  final FoodItem? foodItem;

  const _ResultCard({
    required this.id,
    required this.title,
    required this.tags,
    required this.rating,
    required this.time,
    required this.price,
    required this.imageUrl,
    this.isRestaurant = true,
    this.restaurant,
    this.foodItem,
  });

  @override
  Widget build(BuildContext context) {
    return FoodXCard(
      onTap: () {
        if (isRestaurant && restaurant != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RestaurantDetailsScreen(restaurantId: id),
            ),
          );
        } else if (!isRestaurant && foodItem != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FoodDetailsScreen(
                foodItem: foodItem!,
                heroTag: 'explore_food_${foodItem!.id}',
              ),
            ),
          );
        }
      },
      padding: EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          FoodXImage(
            heroTag: isRestaurant
                ? 'restaurant-$id'
                : 'explore_food_${foodItem?.id}',
            imageUrl: imageUrl,
            fallbackUrl: isRestaurant
                ? MockImages.fallbackRestaurant
                : MockImages.fallbackFood,
            width: 120,
            height: 120,
          ),
          // Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(FoodXDimens.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isRestaurant && restaurant != null)
                        FoodXFavoriteButton(
                          restaurant: restaurant,
                          size: 18,
                          padding: const EdgeInsets.all(4),
                          hasBackground: false,
                        )
                      else if (!isRestaurant && foodItem != null)
                        FoodXFavoriteButton(
                          foodItem: foodItem,
                          size: 18,
                          padding: const EdgeInsets.all(4),
                          hasBackground: false,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tags,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: FoodXColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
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
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// FILTER BOTTOM SHEET
// -----------------------------------------------------------------------------
class _FilterBottomSheet extends StatelessWidget {
  const _FilterBottomSheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: FoodXColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FoodXDimens.lg,
                vertical: FoodXDimens.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filters',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(color: FoodXColors.border, height: 1),
            // Content
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(FoodXDimens.lg),
                children: [
                  _buildSectionTitle(context, 'Rating'),
                  _buildWrapOptions(['4.5+', '4.0+', '3.5+'], '4.0+', context),
                  const SizedBox(height: FoodXDimens.xl),

                  _buildSectionTitle(context, 'Delivery time'),
                  _buildWrapOptions(
                    ['Under 20 min', 'Under 30 min', 'Under 45 min'],
                    'Under 30 min',
                    context,
                  ),
                  const SizedBox(height: FoodXDimens.xl),

                  _buildSectionTitle(context, 'Price'),
                  _buildWrapOptions(['₹', '₹₹', '₹₹₹', '₹₹₹₹'], '₹₹', context),
                  const SizedBox(height: FoodXDimens.xl),

                  _buildSectionTitle(context, 'Dietary'),
                  _buildWrapOptions(
                    ['Vegetarian', 'Vegan', 'Halal', 'Gluten-free'],
                    'Vegetarian',
                    context,
                  ),
                  const SizedBox(height: FoodXDimens.xxxl),
                ],
              ),
            ),
            // Actions
            Container(
              padding: const EdgeInsets.all(FoodXDimens.lg),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: FoodXColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            FoodXDimens.radiusSmall,
                          ),
                        ),
                      ),
                      child: const Text(
                        'Reset',
                        style: TextStyle(color: FoodXColors.textSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(width: FoodXDimens.md),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FoodXColors.flame,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            FoodXDimens.radiusSmall,
                          ),
                        ),
                      ),
                      child: const Text(
                        'Apply filters',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: FoodXDimens.md),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _buildWrapOptions(
    List<String> options,
    String selected,
    BuildContext context,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: options.map((option) {
        final isSelected = option == selected;
        return InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Filter - Coming Soon')),
            );
          },
          borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? FoodXColors.flame.withAlpha(20)
                  : (isDark ? FoodXColors.darkCard : FoodXColors.cloud),
              border: Border.all(
                color: isSelected ? FoodXColors.flame : Colors.transparent,
              ),
              borderRadius: BorderRadius.circular(FoodXDimens.radiusSmall),
            ),
            child: Text(
              option,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? FoodXColors.flame : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
