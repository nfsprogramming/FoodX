import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/theme/motion.dart';
import '../../core/mock_assets/mock_images.dart';
import '../../design_system/components/images/foodx_image.dart';
import '../../models/food_item.dart';
import '../../design_system/components/buttons/foodx_favorite_button.dart';
import '../../design_system/components/buttons/foodx_quantity_control.dart';
import '../../core/di.dart';

class FoodDetailsScreen extends StatefulWidget {
  final FoodItem? foodItem;
  final String heroTag;

  const FoodDetailsScreen({
    super.key,
    this.foodItem,
    this.heroTag = 'food-hero-default',
  });

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen>
    with SingleTickerProviderStateMixin {
  final Map<String, bool> _selectedOptions = {};
  int _quantity = 1;

  double get _basePrice => widget.foodItem?.price ?? 0.0;

  double get _totalPrice {
    return _basePrice * _quantity;
  }

  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: FoodXMotion.cinematic,
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _animController,
            curve: FoodXMotion.springSubtle,
          ),
        );

    if (widget.foodItem != null) {
      for (final option in widget.foodItem!.customizationOptions) {
        _selectedOptions[option] = false;
      }
    }

    // Stagger content reveal after hero completes (or right away, but smoothly)
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _increment() => setState(() => _quantity++);
  void _decrement() {
    if (_quantity > 1) setState(() => _quantity--);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: FoodXDimens.maxContentWidth,
          ),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildHero(context),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Padding(
                      padding: const EdgeInsets.all(FoodXDimens.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFoodInfo(context),
                          const SizedBox(height: FoodXDimens.xl),
                          if (_selectedOptions.isNotEmpty)
                            _buildExtras(context),
                          const SizedBox(height: 120), // Bottom padding
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildStickyBottomCTA(context),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. HERO IMAGE
  // ---------------------------------------------------------------------------
  Widget _buildHero(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 300.0,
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
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      actions: [
        _buildHeroActionButton(context, Icons.share_outlined),
        if (widget.foodItem != null)
          FoodXFavoriteButton(
            foodItem: widget.foodItem,
            size: 24,
            padding: const EdgeInsets.all(12),
          ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: FoodXImage(
          heroTag: widget.heroTag,
          imageUrl: widget.foodItem?.imageUrl ?? MockImages.foodBiryani,
          height: 300,
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildHeroActionButton(BuildContext context, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withAlpha(200),
          shape: BoxShape.circle,
        ),
        child: IconButton(icon: Icon(icon), onPressed: () {}),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. FOOD INFO
  // ---------------------------------------------------------------------------
  Widget _buildFoodInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                widget.foodItem?.name ?? 'Unknown',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            Text(
              '₹${_basePrice.toInt()}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: FoodXColors.flame,
              ),
            ),
          ],
        ),
        const SizedBox(height: FoodXDimens.sm),
        Row(
          children: [
            const Icon(Icons.star, size: 16, color: FoodXColors.success),
            const SizedBox(width: 4),
            Text(
              '${widget.foodItem?.rating ?? 0.0}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: FoodXColors.success,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '(1.2k ratings)', // Assuming review count isn't in foodItem model
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: FoodXColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: FoodXDimens.md),
        Text(
          widget.foodItem?.description ?? '',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: FoodXColors.textSecondary, height: 1.5),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3. CUSTOMIZATION: EXTRAS (Optional)
  // ---------------------------------------------------------------------------
  Widget _buildExtras(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Add extras',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              'Optional',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: FoodXColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: FoodXDimens.md),
        ..._selectedOptions.keys.map((key) {
          return CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: FoodXColors.flame,
            title: Text(
              key,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: _selectedOptions[key]!
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
            value: _selectedOptions[key],
            onChanged: (val) {
              setState(() {
                _selectedOptions[key] = val!;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
          );
        }),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4. STICKY CTA
  // ---------------------------------------------------------------------------
  Widget _buildStickyBottomCTA(BuildContext context) {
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
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: FoodXDimens.maxContentWidth,
          ),
          child: Row(
            children: [
              // Quantity Selector
              FoodXQuantityControl(
                quantity: _quantity,
                onIncrement: _increment,
                onDecrement: _decrement,
                style: FoodXQuantityControlStyle.solid,
              ),
              const SizedBox(width: FoodXDimens.md),
              Expanded(
                child: InkWell(
                  onTap: () {
                    if (widget.foodItem != null) {
                      final customizations = _selectedOptions.entries
                          .where((e) => e.value)
                          .map((e) => e.key)
                          .toList();

                      for (int i = 0; i < _quantity; i++) {
                        di.cartController.addItem(
                          widget.foodItem!,
                          customizations: customizations,
                        );
                      }
                    }
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(FoodXDimens.radiusMedium),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: FoodXColors.flame,
                      borderRadius: BorderRadius.circular(
                        FoodXDimens.radiusMedium,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Add to cart · ₹${_totalPrice.toInt()}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
