import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

import 'package:firebase_core/firebase_core.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'core/di.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final prefs = await SharedPreferences.getInstance();
  di.init(prefs);
  runApp(const FoodXApp());
}

class FoodXApp extends StatelessWidget {
  const FoodXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: di.settingsController,
      builder: (context, _) {
        return MaterialApp(
          title: 'FOODX',
          debugShowCheckedModeBanner: false,
          theme: FoodXTheme.lightTheme,
          darkTheme: FoodXTheme.darkTheme,
          themeMode: di.settingsController.themeMode,
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
