import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'core/translations.dart';
import 'providers/place_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/achievement_provider.dart';
import 'providers/review_provider.dart';
import 'providers/directions_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/video_provider.dart';


import 'screens/splash_screen.dart';
import 'widgets/gamification_overlay.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..tryAutoLogin()),
        ChangeNotifierProvider(create: (_) => TranslationProvider()),
        ChangeNotifierProvider(create: (_) => PlaceProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AchievementProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => DirectionsProvider()),
        ChangeNotifierProvider(create: (_) => VideoProvider()),
      ],
      child: const IncredibleKarnatakaApp(),
    ),
  );
}

class IncredibleKarnatakaApp extends StatelessWidget {
  const IncredibleKarnatakaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    
    return MaterialApp(
      title: 'Incredible Karnataka',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      builder: (context, child) => GamificationOverlay(child: child!),
      home: const SplashScreen(),
    );
  }
}
