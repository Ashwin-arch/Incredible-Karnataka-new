import 'package:flutter/material.dart';

enum AchievementCategory {
  exploration,
  contributions,
  cultureKnowledge,
  travelActivities,
  engagement,
  special,
  levelBased,
}

enum AchievementRarity {
  bronze,
  silver,
  gold,
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final String howToUnlock;
  final IconData icon;
  final int currentProgress;
  final int maxProgress;
  final bool isLocked;
  final int xpValue;
  final int coinValue;
  final AchievementCategory category;
  final AchievementRarity rarity;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.howToUnlock,
    required this.icon,
    this.currentProgress = 0,
    required this.maxProgress,
    this.isLocked = true,
    required this.xpValue,
    this.coinValue = 0,
    required this.category,
    this.rarity = AchievementRarity.bronze,
  });

  double get progressPercentage => (currentProgress / maxProgress).clamp(0.0, 1.0);
  bool get isCompleted => currentProgress >= maxProgress;
}
