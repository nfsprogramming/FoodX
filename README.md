# FOODX 🍔🚀

A modern, high-performance cross-platform food delivery and restaurant discovery application built with Flutter. FOODX provides a refined user experience with fluid animations, a cohesive design system, real-time cart and order tracking, and clean separation of concerns.

---

## Features

- **Onboarding & Authentication**
  - Smooth multi-step onboarding carousel with feature highlights.
  - Firebase Authentication supporting Google Sign-In, phone number verification, and guest browsing.
- **Restaurant Discovery & Home Feed**
  - Interactive categories, trending deals, and curated restaurant feeds.
  - Live search with instant filtering by cuisine, rating, delivery time, and pricing.
- **Detailed Menus & Food Customization**
  - High-resolution dish views with dietary indicators, descriptions, and ratings.
  - Portion and quantity adjustment controls with real-time price calculation.
- **Cart & Seamless Checkout**
  - Persistent cart state across app sessions with floating interactive cart bag indicator.
  - Promo coupon redemption, delivery address selector and manager, and multiple payment methods.
- **Real-Time Order Tracking**
  - Dynamic milestone order tracking (Order Placed, Preparing, Out for Delivery, Delivered).
  - Detailed receipt breakdown, past orders archive, and one-tap reordering.
- **Favorites & Wishlists**
  - Instant one-tap bookmarking for favorite restaurants and popular dishes.
- **User Profile & Theme Control**
  - User details management, delivery address book, and saved payment methods.
  - Light and Dark mode support with persistent theme preference.
- **FOODX Elite Experience**
  - Loyalty dashboard with tier status, savings calculator, and VIP benefits.
- **Custom Design System**
  - Built from foundational tokens: atomic typography, semantic color palettes, elevation shadows, motion curves, and reusable widgets (`FoodXButton`, `FoodXBadge`, `FoodXCard`, `FoodXSearch`, `FoodXSkeleton`, `FoodXBag`, `FoodXBottomNav`).

---

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (Channel stable, Dart SDK `^3.13.4`)
- **State Management**: Reactive Controller pattern using `ChangeNotifier` and `ListenableBuilder`
- **Dependency Injection**: Centralized Service Locator (`lib/core/di.dart`)
- **Local Persistence**: `shared_preferences`
- **Cloud & Auth**: `firebase_core`, `firebase_auth`, `google_sign_in`
- **Image Caching**: `cached_network_image`
- **Formatting**: `intl`
- **Platforms**: Android, iOS, Web, Windows, macOS, Linux

---

## Project Structure

```
lib/
├── controllers/          # State controllers (Cart, Favorites, Orders, User, etc.)
├── core/
│   ├── di.dart           # Service locator & dependency registration
│   ├── mock_assets/      # Curated mock datasets & high-res media
│   ├── storage/          # Local persistence services
│   └── theme/            # Design tokens (colors, typography, motion, shadows)
├── design_system/        # Reusable atomic UI components
│   └── components/       # Badges, buttons, cards, images, inputs, sheets, etc.
├── features/             # App screens and user journeys
│   ├── cart/             # Cart checkout, address and payment sheets
│   ├── elite/            # VIP loyalty dashboard
│   ├── explore/          # Restaurant and food search/filtering
│   ├── favorites/        # Saved restaurants and dishes
│   ├── home/             # Main bottom navigation and home feed
│   ├── onboarding/       # Carousel walkthrough
│   ├── profile/          # User account, theme toggle, and settings
│   ├── restaurant/       # Restaurant profile and dish detail screens
│   ├── splash/           # Splash screen
│   └── tracking/         # Active order tracking and order history
├── models/               # Domain data models (User, FoodItem, Restaurant, Order, etc.)
├── repositories/         # Data repositories with local persistence integration
└── main.dart             # Application entry point
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.13.4 or later)
- [Dart SDK](https://dart.dev/get-dart)
- Android Studio / Xcode / VS Code with Flutter extension
- An active Android/iOS emulator or connected physical device

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/nfsprogramming/FoodX.git
   cd FoodX
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase:**
   - For Android, copy the example configuration:
     ```bash
     cp android/app/google-services.json.example android/app/google-services.json
     ```
   - Update `android/app/google-services.json` with your Firebase project settings.
   - For iOS/Web, configure standard Firebase options as needed.

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## Testing & Quality

Run the test suite:
```bash
flutter test
```

Run static analysis:
```bash
flutter analyze
```

---

## Building Release Artefacts

### Android APK
```bash
flutter build apk --release
```
The output APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

### Android App Bundle (AAB)
```bash
flutter build appbundle --release
```
The output bundle will be generated at `build/app/outputs/bundle/release/app-release.aab`.

---

## Releases

Official releases and installation binaries are published on the [GitHub Releases](https://github.com/nfsprogramming/FoodX/releases) page.

---

## Contributing

Contributions, bug reports, and feature suggestions are welcome. Please follow these steps:
1. Fork the repository.
2. Create your feature branch (`git checkout -b feature/amazing-feature`).
3. Commit your changes (`git commit -m 'Add amazing feature'`).
4. Ensure tests and analysis pass (`flutter test && flutter analyze`).
5. Push to the branch (`git push origin feature/amazing-feature`).
6. Open a Pull Request.

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
