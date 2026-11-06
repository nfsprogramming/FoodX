import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../core/mock_assets/mock_images.dart';
import '../../design_system/components/images/foodx_image.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../tracking/orders_screen.dart';
import '../favorites/favorites_screen.dart';
import '../cart/address_selection_sheet.dart';
import '../cart/payment_selection_sheet.dart';
import '../../core/di.dart';
import '../splash/splash_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings - Coming Soon')),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 800) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: _buildProfileSidebar(context)),
                    const SizedBox(width: FoodXDimens.xl),
                    Expanded(flex: 6, child: _buildSettingsContent(context)),
                  ],
                ),
              ),
            );
          }
          return _buildMobileContent(context);
        },
      ),
    );
  }

  Widget _buildProfileSidebar(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: FoodXDimens.xl),
          _buildStats(context),
          const SizedBox(height: FoodXDimens.xl),
          _buildQuickActions(context),
        ],
      ),
    );
  }

  Widget _buildMobileContent(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
      children: [
        _buildHeader(context),
        const SizedBox(height: FoodXDimens.xl),
        _buildStats(context),
        const SizedBox(height: FoodXDimens.xl),
        _buildQuickActions(context),
        const SizedBox(height: FoodXDimens.xxl),
        _buildSettingsContent(context),
        const SizedBox(height: 120), // Bottom nav padding
      ],
    );
  }

  Widget _buildSettingsContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Your FOODX'),
        _buildSettingsRow(context, Icons.history, 'Orders', () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OrdersScreen()),
          );
        }),
        _buildSettingsRow(context, Icons.favorite_border, 'Favorites', () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FavoritesScreen()),
          );
        }),
        _buildSettingsRow(
          context,
          Icons.location_on_outlined,
          'Saved addresses',
          () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const AddressSelectionSheet(),
            );
          },
        ),
        const SizedBox(height: FoodXDimens.xl),

        _buildSectionHeader(context, 'Preferences'),
        ListenableBuilder(
          listenable: di.settingsController,
          builder: (context, _) {
            final isNotifEnabled = di.settingsController.notificationsEnabled;
            return _buildSettingsRow(
              context,
              isNotifEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              'Notifications: ${isNotifEnabled ? 'On' : 'Off'}',
              () {
                di.settingsController.setNotificationsEnabled(!isNotifEnabled);
              },
            );
          },
        ),
        ListenableBuilder(
          listenable: di.settingsController,
          builder: (context, _) {
            final theme = di.settingsController.themeMode;
            final themeName = theme == ThemeMode.system
                ? 'System'
                : (theme == ThemeMode.dark ? 'Dark' : 'Light');
            return _buildSettingsRow(
              context,
              Icons.dark_mode_outlined,
              'Appearance: $themeName',
              () {
                _showThemeSelectionDialog(context);
              },
            );
          },
        ),
        _buildSettingsRow(context, Icons.language, 'Language', () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Language selection not implemented yet'),
            ),
          );
        }),
        const SizedBox(height: FoodXDimens.xl),

        _buildSectionHeader(context, 'Account'),
        _buildSettingsRow(
          context,
          Icons.person_outline,
          'Personal information',
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Edit profile coming soon')),
            );
          },
        ),
        _buildSettingsRow(context, Icons.payment, 'Payment methods', () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => const PaymentSelectionSheet(),
          );
        }),
        _buildSettingsRow(context, Icons.privacy_tip_outlined, 'Privacy', () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Privacy settings not implemented yet'),
            ),
          );
        }),
        _buildSettingsRow(context, Icons.help_outline, 'Help & support', () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Help & support coming soon')),
          );
        }),
        const SizedBox(height: FoodXDimens.xl),

        _buildLogoutButton(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return ListenableBuilder(
      listenable: di.userController,
      builder: (context, _) {
        final user = di.userController.currentUser;
        return Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: FoodXColors.border.withAlpha(50)),
              ),
              child: ClipOval(
                child: FoodXImage(
                  imageUrl: user?.avatarUrl ?? MockImages.userAvatar,
                  width: 80,
                  height: 80,
                ),
              ),
            ),
            const SizedBox(width: FoodXDimens.xl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (user?.name != null && user!.name.isNotEmpty)
                        ? user.name
                        : 'Hi there',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  if (user?.email.isNotEmpty == true)
                    Text(
                      user!.email,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: FoodXColors.textSecondary),
                    ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Edit profile coming soon'),
                        ),
                      );
                    },
                    child: Text(
                      'Edit profile',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: FoodXColors.flame,
                        fontWeight: FontWeight.w800,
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

  Widget _buildStats(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        di.orderController,
        di.favoritesController,
      ]),
      builder: (context, _) {
        final orderCount = di.orderController.orderHistory.length.toString();
        final favCount =
            di.favoritesController.favoriteRestaurants.length +
            di.favoritesController.favoriteFoods.length;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStatItem(context, orderCount, 'Orders'),
            _buildStatItem(context, favCount.toString(), 'Favorites'),
            _buildStatItem(context, '0', 'Vouchers'),
          ],
        );
      },
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: FoodXColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildQuickActionItem(
          context,
          Icons.history,
          'Orders',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OrdersScreen()),
            );
          },
        ),
        _buildQuickActionItem(
          context,
          Icons.favorite_border,
          'Favorites',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            );
          },
        ),
        _buildQuickActionItem(
          context,
          Icons.location_on_outlined,
          'Addresses',
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const AddressSelectionSheet(),
            );
          },
        ),
        _buildQuickActionItem(
          context,
          Icons.payment,
          'Payment',
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const PaymentSelectionSheet(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionItem(
    BuildContext context,
    IconData icon,
    String label, {
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        FoodXCard(
          onTap: onTap ?? () {},
          padding: const EdgeInsets.all(FoodXDimens.md),
          child: Icon(icon, color: FoodXColors.textPrimaryLight),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: FoodXDimens.md),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: FoodXColors.textSecondary,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingsRow(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: FoodXDimens.md),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: FoodXColors.border.withAlpha(50)),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: FoodXColors.textSecondary, size: 24),
            const SizedBox(width: FoodXDimens.lg),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: FoodXColors.border,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return InkWell(
      onTap: () {
        _showLogoutDialog(context);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: FoodXDimens.md),
        child: Text(
          'Log out',
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: FoodXColors.error, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FoodXDimens.radiusLarge),
        ),
        title: Text(
          'Log out of FOODX?',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        content: Text(
          'You can sign back in anytime.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: FoodXColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: FoodXColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await di.userController.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const SplashScreen()),
                  (route) => false,
                );
              }
            },
            child: Text(
              'Log out',
              style: TextStyle(
                color: FoodXColors.error,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showThemeSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FoodXDimens.radiusLarge),
          ),
          title: Text(
            'Select Appearance',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Light'),
                onTap: () {
                  di.settingsController.setThemeMode(ThemeMode.light);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Dark'),
                onTap: () {
                  di.settingsController.setThemeMode(ThemeMode.dark);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('System'),
                onTap: () {
                  di.settingsController.setThemeMode(ThemeMode.system);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
