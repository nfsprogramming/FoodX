import '../models/restaurant.dart';
import '../models/food_item.dart';

class RestaurantRepository {
  Future<List<Restaurant>> getRestaurants() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      Restaurant(
        id: '1',
        name: 'The Bowl House',
        imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80',
        cuisine: 'Healthy • Bowls',
        rating: 4.8,
        reviewCount: 420,
        deliveryTime: '20-30 min',
        distance: '1.2 km',
        priceRange: '\$\$',
        isOpen: true,
        offers: const ['20% OFF'],
        categories: const ['Healthy', 'Bowls'],
        menu: [
          FoodItem(
            id: 'f1',
            restaurantId: '1',
            name: 'Quinoa Power Bowl',
            description:
                'Avocado, roasted sweet potato, kale, and lemon tahini',
            imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80',
            price: 250.0,
            category: 'Bowls',
            dietaryInformation: 'Veg',
            rating: 4.8,
            customizationOptions: const ['Extra Tofu', 'No Onion'],
            available: true,
          ),
          FoodItem(
            id: 'f2',
            restaurantId: '1',
            name: 'Mediterranean Salad',
            description: 'Feta, olives, cucumber, cherry tomatoes, olive oil',
            imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=800&q=80',
            price: 210.0,
            category: 'Healthy',
            dietaryInformation: 'Veg',
            rating: 4.6,
            customizationOptions: const ['Extra Feta'],
            available: true,
          ),
        ],
      ),
      Restaurant(
        id: '2',
        name: 'Urban Spatula',
        imageUrl: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800&q=80',
        cuisine: 'Continental • Italian',
        rating: 4.5,
        reviewCount: 310,
        deliveryTime: '30-45 min',
        distance: '2.5 km',
        priceRange: '\$\$\$',
        isOpen: true,
        offers: const ['Free Delivery'],
        categories: const ['Continental', 'Italian'],
        menu: [
          FoodItem(
            id: 'f3',
            restaurantId: '2',
            name: 'Truffle Mushroom Pasta',
            description:
                'Penne pasta with creamy truffle sauce and wild mushrooms',
            imageUrl: 'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=800&q=80',
            price: 350.0,
            category: 'Italian',
            dietaryInformation: 'Veg',
            rating: 4.7,
            customizationOptions: const ['Extra Parmesan'],
            available: true,
          ),
        ],
      ),
      Restaurant(
        id: '3',
        name: 'Sushi Samba',
        imageUrl: 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=800&q=80',
        cuisine: 'Japanese • Sushi',
        rating: 4.9,
        reviewCount: 850,
        deliveryTime: '25-40 min',
        distance: '3.0 km',
        priceRange: '\$\$\$',
        isOpen: true,
        offers: const [],
        categories: const ['Japanese', 'Sushi'],
        menu: [
          FoodItem(
            id: 'f4',
            restaurantId: '3',
            name: 'Spicy Tuna Roll',
            description: 'Fresh tuna with spicy mayo and cucumber',
            imageUrl: 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=800&q=80',
            price: 450.0,
            category: 'Sushi',
            dietaryInformation: 'Non-Veg',
            rating: 4.9,
            customizationOptions: const ['Extra Wasabi'],
            available: true,
          ),
        ],
      ),
      Restaurant(
        id: '4',
        name: 'Burger Joint',
        imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800&q=80',
        cuisine: 'American • Burgers',
        rating: 4.6,
        reviewCount: 520,
        deliveryTime: '15-25 min',
        distance: '1.5 km',
        priceRange: '\$',
        isOpen: true,
        offers: const ['Buy 1 Get 1'],
        categories: const ['American', 'Burgers'],
        menu: [
          FoodItem(
            id: 'f5',
            restaurantId: '4',
            name: 'Double Cheeseburger',
            description: 'Two smash patties, double cheddar, house sauce',
            imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800&q=80',
            price: 280.0,
            category: 'Burgers',
            dietaryInformation: 'Non-Veg',
            rating: 4.8,
            customizationOptions: const ['Add Bacon', 'No Pickles'],
            available: true,
          ),
        ],
      ),
    ];
  }

  Future<Restaurant?> getRestaurantById(String id) async {
    final restaurants = await getRestaurants();
    try {
      return restaurants.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }
}
