import 'package:flutter/material.dart';

import '../../design_system/components/navigation/foodx_bottom_nav.dart';
import '../explore/explore_screen.dart';
import '../tracking/orders_screen.dart';
import '../favorites/favorites_screen.dart';
import '../profile/profile_screen.dart';
import '../../core/di.dart';
import '../elite/elite_dashboard.dart';
import 'home_feed.dart';
import '../cart/cart_screen.dart';
import '../../design_system/components/cart/foodx_bag.dart';
import '../../design_system/components/sheets/auth_bottom_sheet.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Preload essential data
    di.userController.loadCurrentUser();
    di.restaurantController.loadRestaurants();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Stack(
        children: [
          // Feed changes based on navigation index
          // Currently we just show HomeFeed for index 0 and placeholders for others
          IndexedStack(
            index: _currentIndex,
            children: [
              const HomeFeed(),
              const ExploreScreen(),
              const OrdersScreen(),
              const FavoritesScreen(),
              const ProfileScreen(),
            ],
          ),

          // Floating Bottom Nav always on top
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FoodXBottomNav(
              currentIndex: _currentIndex,
              onTap: (index) {
                // Indices 2 (Orders), 3 (Favorites), 4 (Profile) require auth
                if ((index == 2 || index == 3 || index == 4) &&
                    !di.userController.isAuthenticated) {
                  AuthBottomSheet.show(
                    context,
                    onAuthComplete: () {
                      if (mounted) {
                        setState(() {
                          _currentIndex = index;
                        });
                      }
                    },
                    showGuestOption: false,
                  );
                  return;
                }
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          ),

          // ELITE Toggle FAB
          Positioned(
            right: 16,
            bottom: 100, // Above bottom nav
            child: FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EliteDashboard()),
                );
              },
              backgroundColor: const Color(0xFF070707), // Elite Black
              icon: const Icon(
                Icons.star,
                color: Color(0xFFD6B36A),
              ), // Champagne Gold
              label: const Text(
                'ELITE',
                style: TextStyle(
                  color: Color(0xFFD6B36A),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),

          // Floating Cart Bag
          Positioned(
            left: 16,
            bottom: 100,
            child: ListenableBuilder(
              listenable: di.cartController,
              builder: (context, _) {
                if (di.cartController.items.isEmpty) {
                  return const SizedBox.shrink();
                }

                return FoodXBag(
                  key: di.cartBagKey,
                  itemCount: di.cartController.totalQuantity,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
