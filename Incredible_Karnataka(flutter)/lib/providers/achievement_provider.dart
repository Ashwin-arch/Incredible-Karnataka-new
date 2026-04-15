import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/achievement.dart';

class AchievementProvider extends ChangeNotifier {
  // Streams for global animations
  final _unlockController = StreamController<Achievement>.broadcast();
  final _levelUpController = StreamController<int>.broadcast();

  Stream<Achievement> get onAchievementUnlocked => _unlockController.stream;
  Stream<int> get onLevelUp => _levelUpController.stream;

  @override
  void dispose() {
    _unlockController.close();
    _levelUpController.close();
    super.dispose();
  }

  final List<Achievement> _achievements = [
    // 🌍 1. Exploration Achievements
    Achievement(id: 'exp_1', title: 'First Step', description: 'Your journey across Karnataka begins here!', howToUnlock: 'Visit or view your first location', icon: LucideIcons.map, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 10, coinValue: 20, category: AchievementCategory.exploration, rarity: AchievementRarity.bronze),
    Achievement(id: 'exp_5', title: 'Curious Traveler', description: 'Curiosity leads you to new places.', howToUnlock: 'Visit 5 different places', icon: LucideIcons.search, currentProgress: 3, maxProgress: 5, isLocked: true, xpValue: 30, coinValue: 50, category: AchievementCategory.exploration, rarity: AchievementRarity.bronze),
    Achievement(id: 'exp_10', title: 'Explorer', description: 'You’re no longer a beginner—you explore with purpose.', howToUnlock: 'Visit 10 places', icon: LucideIcons.map, currentProgress: 3, maxProgress: 10, isLocked: true, xpValue: 50, coinValue: 100, category: AchievementCategory.exploration, rarity: AchievementRarity.silver),
    Achievement(id: 'exp_25', title: 'Wanderer', description: 'The road calls, and you answer.', howToUnlock: 'Visit 25 places', icon: LucideIcons.compass, currentProgress: 3, maxProgress: 25, isLocked: true, xpValue: 100, coinValue: 250, category: AchievementCategory.exploration, rarity: AchievementRarity.gold),
    Achievement(id: 'exp_50', title: 'Karnataka Explorer', description: 'You’ve truly embraced the spirit of Karnataka!', howToUnlock: 'Visit 50 places', icon: LucideIcons.trophy, currentProgress: 3, maxProgress: 50, isLocked: true, xpValue: 250, coinValue: 500, category: AchievementCategory.exploration, rarity: AchievementRarity.gold),
    Achievement(id: 'exp_dist_1', title: 'District Starter', description: 'Your first district explored—many more await.', howToUnlock: 'Visit places in 1 district', icon: LucideIcons.mapPin, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 20, coinValue: 40, category: AchievementCategory.exploration, rarity: AchievementRarity.bronze),
    Achievement(id: 'exp_dist_master', title: 'District Master', description: 'You know this district like a local.', howToUnlock: 'Visit all major places in a district', icon: LucideIcons.landmark, currentProgress: 2, maxProgress: 8, isLocked: true, xpValue: 120, coinValue: 200, category: AchievementCategory.exploration, rarity: AchievementRarity.silver),
    Achievement(id: 'exp_dist_5', title: 'State Explorer', description: 'You’re mapping Karnataka step by step.', howToUnlock: 'Visit 5 different districts', icon: LucideIcons.navigation, currentProgress: 1, maxProgress: 5, isLocked: true, xpValue: 150, coinValue: 300, category: AchievementCategory.exploration, rarity: AchievementRarity.silver),
    Achievement(id: 'exp_hidden', title: 'Hidden Gem Finder', description: 'You discover what others miss.', howToUnlock: 'Visit low-popularity or hidden locations', icon: LucideIcons.ghost, currentProgress: 0, maxProgress: 3, isLocked: true, xpValue: 80, coinValue: 150, category: AchievementCategory.exploration, rarity: AchievementRarity.silver),
    Achievement(id: 'exp_sunrise', title: 'Sunrise Seeker', description: 'You chase the first light of the day.', howToUnlock: 'Visit sunrise spots early morning', icon: LucideIcons.sunrise, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 60, coinValue: 100, category: AchievementCategory.exploration, rarity: AchievementRarity.bronze),
    Achievement(id: 'exp_sunset', title: 'Sunset Lover', description: 'You stay till the sky turns gold.', howToUnlock: 'Visit sunset viewpoints', icon: LucideIcons.sunset, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 60, coinValue: 100, category: AchievementCategory.exploration, rarity: AchievementRarity.bronze),

    // 📸 2. Contribution Achievements
    Achievement(id: 'cont_1', title: 'First Upload', description: 'Your first memory shared with the world.', howToUnlock: 'Upload 1 photo', icon: LucideIcons.camera, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 15, coinValue: 30, category: AchievementCategory.contributions, rarity: AchievementRarity.bronze),
    Achievement(id: 'cont_5', title: 'Photographer', description: 'Capturing moments, one click at a time.', howToUnlock: 'Upload 5 photos', icon: LucideIcons.image, currentProgress: 2, maxProgress: 5, isLocked: true, xpValue: 50, coinValue: 100, category: AchievementCategory.contributions, rarity: AchievementRarity.silver),
    Achievement(id: 'cont_10', title: 'Visual Storyteller', description: 'You tell stories through visuals.', howToUnlock: 'Upload 10 photos/videos', icon: LucideIcons.film, currentProgress: 2, maxProgress: 10, isLocked: true, xpValue: 100, coinValue: 200, category: AchievementCategory.contributions, rarity: AchievementRarity.gold),
    Achievement(id: 'cont_rev_3', title: 'Reviewer', description: 'Your voice helps others explore better.', howToUnlock: 'Write 3 reviews', icon: LucideIcons.messageSquare, currentProgress: 1, maxProgress: 3, isLocked: true, xpValue: 40, coinValue: 80, category: AchievementCategory.contributions, rarity: AchievementRarity.bronze),
    Achievement(id: 'cont_rev_10', title: 'Critic', description: 'Thoughtful insights define your journey.', howToUnlock: 'Write 10 reviews', icon: LucideIcons.penTool, currentProgress: 1, maxProgress: 10, isLocked: true, xpValue: 100, coinValue: 200, category: AchievementCategory.contributions, rarity: AchievementRarity.silver),
    Achievement(id: 'cont_blog', title: 'Blogger', description: 'You go beyond visits—you share experiences.', howToUnlock: 'Write 1 detailed blog', icon: LucideIcons.bookOpen, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 80, coinValue: 150, category: AchievementCategory.contributions, rarity: AchievementRarity.silver),
    Achievement(id: 'cont_total_20', title: 'Content Creator', description: 'You actively shape the community.', howToUnlock: '20+ total contributions', icon: LucideIcons.palette, currentProgress: 4, maxProgress: 20, isLocked: true, xpValue: 150, coinValue: 300, category: AchievementCategory.contributions, rarity: AchievementRarity.silver),
    Achievement(id: 'cont_total_50', title: 'Top Contributor', description: 'A pillar of the travel community.', howToUnlock: '50+ contributions', icon: LucideIcons.medal, currentProgress: 4, maxProgress: 50, isLocked: true, xpValue: 300, coinValue: 600, category: AchievementCategory.contributions, rarity: AchievementRarity.gold),
    Achievement(id: 'cont_likes_25', title: 'Community Favorite', description: 'People love your content!', howToUnlock: 'Receive 25 likes', icon: LucideIcons.heart, currentProgress: 12, maxProgress: 25, isLocked: true, xpValue: 120, coinValue: 240, category: AchievementCategory.contributions, rarity: AchievementRarity.silver),
    Achievement(id: 'cont_likes_100', title: 'Influencer', description: 'Your impact reaches everyone.', howToUnlock: 'Receive 100 likes', icon: LucideIcons.sparkles, currentProgress: 12, maxProgress: 100, isLocked: true, xpValue: 300, coinValue: 600, category: AchievementCategory.contributions, rarity: AchievementRarity.gold),

    // 🎭 3. Culture & Knowledge Achievements
    Achievement(id: 'cul_1', title: 'Culture Curious', description: 'Your curiosity opens doors to traditions.', howToUnlock: 'View cultural content', icon: LucideIcons.landmark, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 10, coinValue: 20, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.bronze),
    Achievement(id: 'cul_5', title: 'Culture Enthusiast', description: 'You embrace traditions deeply.', howToUnlock: 'Explore 5 traditions', icon: LucideIcons.scroll, currentProgress: 2, maxProgress: 5, isLocked: true, xpValue: 60, coinValue: 120, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.silver),
    Achievement(id: 'cul_hist_10', title: 'History Buff', description: 'You connect with the past.', howToUnlock: 'Read 10 articles', icon: LucideIcons.library, currentProgress: 4, maxProgress: 10, isLocked: true, xpValue: 80, coinValue: 160, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.silver),
    Achievement(id: 'cul_heritage', title: 'Heritage Keeper', description: 'Preserving history through exploration.', howToUnlock: 'Visit historical places', icon: LucideIcons.columns, currentProgress: 3, maxProgress: 5, isLocked: true, xpValue: 100, coinValue: 200, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.silver),
    Achievement(id: 'cul_food_5', title: 'Food Explorer', description: 'Every dish tells a story.', howToUnlock: 'Explore 5 local foods', icon: LucideIcons.utensils, currentProgress: 2, maxProgress: 5, isLocked: true, xpValue: 70, coinValue: 140, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.bronze),
    Achievement(id: 'cul_festival', title: 'Festival Lover', description: 'You celebrate Karnataka’s vibrant festivals.', howToUnlock: 'View festival events', icon: LucideIcons.tent, currentProgress: 1, maxProgress: 3, isLocked: true, xpValue: 60, coinValue: 120, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.bronze),
    Achievement(id: 'cul_event', title: 'Event Explorer', description: 'Always in the loop of what’s happening.', howToUnlock: 'Check event listings', icon: LucideIcons.calendar, currentProgress: 5, maxProgress: 10, isLocked: true, xpValue: 40, coinValue: 80, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.bronze),
    Achievement(id: 'cul_quiz_1', title: 'Quiz Beginner', description: 'Your learning journey begins.', howToUnlock: 'Complete 1 quiz', icon: LucideIcons.graduationCap, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 20, coinValue: 40, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.bronze),
    Achievement(id: 'cul_quiz_10', title: 'Quiz Master', description: 'Knowledge is your strength.', howToUnlock: 'Complete 10 quizzes', icon: LucideIcons.graduationCap, currentProgress: 1, maxProgress: 10, isLocked: true, xpValue: 120, coinValue: 240, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.gold),
    Achievement(id: 'cul_lang', title: 'Kannada Explorer', description: 'You connect through language.', howToUnlock: 'Learn basic Kannada phrases', icon: LucideIcons.languages, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 50, coinValue: 100, category: AchievementCategory.cultureKnowledge, rarity: AchievementRarity.silver),

    // 🧭 4. Travel Activity Achievements
    Achievement(id: 'act_trek', title: 'Trekker', description: 'You conquer trails and heights.', howToUnlock: 'Visit trekking locations', icon: LucideIcons.mountain, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 80, coinValue: 160, category: AchievementCategory.travelActivities, rarity: AchievementRarity.silver),
    Achievement(id: 'act_mtn', title: 'Mountain Explorer', description: 'Hills are your second home.', howToUnlock: 'Visit hill stations', icon: LucideIcons.mountainSnow, currentProgress: 1, maxProgress: 3, isLocked: true, xpValue: 90, coinValue: 180, category: AchievementCategory.travelActivities, rarity: AchievementRarity.silver),
    Achievement(id: 'act_beach', title: 'Beach Hopper', description: 'You follow the rhythm of the waves.', howToUnlock: 'Visit beaches', icon: LucideIcons.palmtree, currentProgress: 1, maxProgress: 3, isLocked: true, xpValue: 70, coinValue: 140, category: AchievementCategory.travelActivities, rarity: AchievementRarity.bronze),
    Achievement(id: 'act_temple', title: 'Temple Visitor', description: 'You explore spiritual landmarks.', howToUnlock: 'Visit temples', icon: LucideIcons.landmark, currentProgress: 2, maxProgress: 5, isLocked: true, xpValue: 60, coinValue: 120, category: AchievementCategory.travelActivities, rarity: AchievementRarity.bronze),
    Achievement(id: 'act_rel_5', title: 'Pilgrim', description: 'A journey of devotion and discovery.', howToUnlock: 'Visit 5 religious places', icon: LucideIcons.church, currentProgress: 2, maxProgress: 5, isLocked: true, xpValue: 120, coinValue: 240, category: AchievementCategory.travelActivities, rarity: AchievementRarity.silver),
    Achievement(id: 'act_wild', title: 'Wildlife Explorer', description: 'You step into the wild.', howToUnlock: 'Visit wildlife areas', icon: LucideIcons.dog, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 100, coinValue: 200, category: AchievementCategory.travelActivities, rarity: AchievementRarity.gold),
    Achievement(id: 'act_nature', title: 'Nature Lover', description: 'You seek peace in nature.', howToUnlock: 'Visit eco-tourism spots', icon: LucideIcons.leaf, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 90, coinValue: 180, category: AchievementCategory.travelActivities, rarity: AchievementRarity.silver),
    Achievement(id: 'act_multi_3', title: 'Adventurer', description: 'You try everything once!', howToUnlock: 'Try 3 different activity types', icon: LucideIcons.zap, currentProgress: 1, maxProgress: 3, isLocked: true, xpValue: 110, coinValue: 220, category: AchievementCategory.travelActivities, rarity: AchievementRarity.gold),
    Achievement(id: 'act_camp', title: 'Camper', description: 'Nights under the stars define you.', howToUnlock: 'Visit camping locations', icon: LucideIcons.tent, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 80, coinValue: 160, category: AchievementCategory.travelActivities, rarity: AchievementRarity.silver),

    // 🔥 5. Engagement Achievements
    Achievement(id: 'eng_login', title: 'First Login', description: 'Welcome to your journey!', howToUnlock: 'Create account', icon: LucideIcons.userPlus, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 5, coinValue: 10, category: AchievementCategory.engagement, rarity: AchievementRarity.bronze),
    Achievement(id: 'eng_streak_3', title: 'Daily Explorer', description: 'Consistency builds explorers.', howToUnlock: 'Login for 3 days', icon: LucideIcons.flame, currentProgress: 2, maxProgress: 3, isLocked: true, xpValue: 30, coinValue: 60, category: AchievementCategory.engagement, rarity: AchievementRarity.silver),
    Achievement(id: 'eng_streak_7', title: 'Streak Master', description: 'You never miss a day.', howToUnlock: '7-day login streak', icon: LucideIcons.gauge, currentProgress: 2, maxProgress: 7, isLocked: true, xpValue: 80, coinValue: 160, category: AchievementCategory.engagement, rarity: AchievementRarity.gold),
    Achievement(id: 'eng_30_days', title: 'Consistent Explorer', description: 'A true regular traveler.', howToUnlock: 'Use app for 30 days', icon: LucideIcons.calendarCheck, currentProgress: 2, maxProgress: 30, isLocked: true, xpValue: 150, coinValue: 300, category: AchievementCategory.engagement, rarity: AchievementRarity.gold),
    Achievement(id: 'eng_save_5', title: 'Planner', description: 'You plan before you explore.', howToUnlock: 'Save 5 places', icon: LucideIcons.bookmark, currentProgress: 5, maxProgress: 5, isLocked: false, xpValue: 40, coinValue: 80, category: AchievementCategory.engagement, rarity: AchievementRarity.bronze),
    Achievement(id: 'eng_save_15', title: 'Organizer', description: 'Your trips are well structured.', howToUnlock: 'Save 15 places', icon: LucideIcons.clipboardList, currentProgress: 5, maxProgress: 15, isLocked: true, xpValue: 100, coinValue: 200, category: AchievementCategory.engagement, rarity: AchievementRarity.silver),
    Achievement(id: 'eng_iti_1', title: 'Trip Creator', description: 'You build journeys, not just trips.', howToUnlock: 'Create itinerary', icon: LucideIcons.map, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 60, coinValue: 120, category: AchievementCategory.engagement, rarity: AchievementRarity.silver),
    Achievement(id: 'eng_iti_5', title: 'Pro Planner', description: 'Planning is your superpower.', howToUnlock: 'Create 5 itineraries', icon: LucideIcons.settings, currentProgress: 0, maxProgress: 5, isLocked: true, xpValue: 150, coinValue: 300, category: AchievementCategory.engagement, rarity: AchievementRarity.gold),
    Achievement(id: 'eng_share', title: 'Sharer', description: 'Sharing is caring.', howToUnlock: 'Share locations', icon: LucideIcons.share2, currentProgress: 2, maxProgress: 5, isLocked: true, xpValue: 30, coinValue: 60, category: AchievementCategory.engagement, rarity: AchievementRarity.bronze),
    Achievement(id: 'eng_invite', title: 'Social Explorer', description: 'You bring others along.', howToUnlock: 'Invite friends', icon: LucideIcons.users, currentProgress: 1, maxProgress: 5, isLocked: true, xpValue: 80, coinValue: 160, category: AchievementCategory.engagement, rarity: AchievementRarity.silver),

    // 🏅 6. Special / Hidden Achievements
    Achievement(id: 'spc_secret', title: 'Secret Explorer', description: 'You discovered something not everyone can.', howToUnlock: 'Unlock hidden location', icon: LucideIcons.key, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 150, coinValue: 300, category: AchievementCategory.special, rarity: AchievementRarity.gold),
    Achievement(id: 'spc_rain', title: 'Monsoon Traveler', description: 'You travel when others stay home.', howToUnlock: 'Visit during rainy season', icon: LucideIcons.cloudRain, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 100, coinValue: 200, category: AchievementCategory.special, rarity: AchievementRarity.silver),
    Achievement(id: 'spc_night', title: 'Night Explorer', description: 'The night reveals a different world.', howToUnlock: 'Explore locations at night', icon: LucideIcons.moon, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 80, coinValue: 160, category: AchievementCategory.special, rarity: AchievementRarity.silver),
    Achievement(id: 'spc_morning', title: 'Early Bird', description: 'You rise before the world does.', howToUnlock: 'Use app early morning', icon: LucideIcons.alarmClock, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 50, coinValue: 100, category: AchievementCategory.special, rarity: AchievementRarity.bronze),
    Achievement(id: 'spc_late_night', title: 'Late Night Explorer', description: 'You explore when others sleep.', howToUnlock: 'Use app late night', icon: LucideIcons.sparkles, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 50, coinValue: 100, category: AchievementCategory.special, rarity: AchievementRarity.bronze),
    Achievement(id: 'spc_offbeat', title: 'Offbeat Explorer', description: 'You avoid the crowd.', howToUnlock: 'Visit low-popularity places', icon: LucideIcons.map, currentProgress: 1, maxProgress: 3, isLocked: true, xpValue: 120, coinValue: 240, category: AchievementCategory.special, rarity: AchievementRarity.silver),
    Achievement(id: 'spc_speed', title: 'Speed Explorer', description: 'Fast, focused, unstoppable.', howToUnlock: 'Visit 5 places in one day', icon: LucideIcons.timer, currentProgress: 1, maxProgress: 5, isLocked: true, xpValue: 150, coinValue: 300, category: AchievementCategory.special, rarity: AchievementRarity.gold),
    Achievement(id: 'spc_lucky', title: 'Lucky Explorer', description: 'Luck is on your side.', howToUnlock: 'Random unlock', icon: LucideIcons.dice5, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 100, coinValue: 200, category: AchievementCategory.special, rarity: AchievementRarity.silver),
    Achievement(id: 'spc_fest_part', title: 'Festival Participant', description: 'You experience culture live.', howToUnlock: 'Attend festival event', icon: LucideIcons.ticket, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 120, coinValue: 240, category: AchievementCategory.special, rarity: AchievementRarity.silver),

    // 🎖️ 7. Level-Based Achievements
    Achievement(id: 'lvl_1', title: 'Beginner Traveler', description: 'Start your journey across Karnataka.', howToUnlock: 'Reach Level 1', icon: LucideIcons.award, currentProgress: 1, maxProgress: 1, isLocked: false, xpValue: 0, coinValue: 0, category: AchievementCategory.levelBased, rarity: AchievementRarity.bronze),
    Achievement(id: 'lvl_5', title: 'Explorer', description: 'A regular explorer of our beautiful state.', howToUnlock: 'Reach Level 5', icon: LucideIcons.award, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 0, coinValue: 0, category: AchievementCategory.levelBased, rarity: AchievementRarity.silver),
    Achievement(id: 'lvl_10', title: 'Adventurer', description: 'An active traveler with a taste for discovery.', howToUnlock: 'Reach Level 10', icon: LucideIcons.award, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 0, coinValue: 0, category: AchievementCategory.levelBased, rarity: AchievementRarity.silver),
    Achievement(id: 'lvl_20', title: 'Karnataka Pro', description: 'Highly experienced in all things Karnataka.', howToUnlock: 'Reach Level 20', icon: LucideIcons.award, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 0, coinValue: 0, category: AchievementCategory.levelBased, rarity: AchievementRarity.gold),
    Achievement(id: 'lvl_50', title: 'Legend of Karnataka', description: 'An elite explorer who has seen it all.', howToUnlock: 'Reach Level 50', icon: LucideIcons.crown, currentProgress: 0, maxProgress: 1, isLocked: true, xpValue: 0, coinValue: 0, category: AchievementCategory.levelBased, rarity: AchievementRarity.gold),
  ];

  // 💰 State
  int _coins = 1250;
  int _streak = 3;
  int _placesVisited = 12;
  int _districtsCompleted = 2;
  int _shopsVisited = 5;

  // 📋 Mock Data Structures
  final List<Map<String, dynamic>> _dailyChallenges = [
    {'title': 'Visit 1 new place', 'coins': 50, 'progress': 0, 'total': 1, 'isDone': false},
    {'title': 'Upload a photo', 'coins': 30, 'progress': 1, 'total': 1, 'isDone': true},
  ];

  final List<Map<String, dynamic>> _aiMissions = [
    {
      'title': 'Hidden Temple Mystery',
      'description': 'Visit a hidden temple nearby to earn 2x rewards!',
      'reward': '200 Coins + 50 XP',
      'accent': const Color(0xFF00E5FF),
    },
  ];

  final List<Map<String, dynamic>> _rewardsStore = [
    {'title': 'Handicrafts 20% Off', 'subtitle': 'Cauvery Emporium', 'price': 500, 'icon': LucideIcons.shoppingBag},
    {'title': 'Free Filter Coffee', 'subtitle': 'MTR Cafe Voucher', 'price': 300, 'icon': LucideIcons.coffee},
    {'title': 'Heritage Tour Disc.', 'subtitle': '15% Off Hampi Tours', 'price': 800, 'icon': LucideIcons.map},
  ];

  final List<Map<String, dynamic>> _leaderboard = [
    {'rank': 1, 'name': 'Arjun K.', 'points': 4500, 'avatar': 'A'},
    {'rank': 2, 'name': 'Priya S.', 'points': 3800, 'avatar': 'P'},
    {'rank': 3, 'name': 'You', 'points': 1250, 'avatar': 'Y'},
    {'rank': 4, 'name': 'Kiran R.', 'points': 900, 'avatar': 'K'},
  ];

  // 🚀 Getters
  List<Achievement> get achievements => _achievements;
  int get coins => _coins;
  int get streak => _streak;
  int get placesVisited => _placesVisited;
  int get districtsCompleted => _districtsCompleted;
  int get shopsVisited => _shopsVisited;
  List<Map<String, dynamic>> get dailyChallenges => _dailyChallenges;
  List<Map<String, dynamic>> get aiMissions => _aiMissions;
  List<Map<String, dynamic>> get rewardsStore => _rewardsStore;
  List<Map<String, dynamic>> get leaderboard => _leaderboard;

  int get totalXP {
    int xp = 0;
    for (var a in _achievements) {
      if (a.isCompleted) {
        xp += a.xpValue;
      }
    }
    return xp;
  }

  int get currentLevel {
    int xp = totalXP;
    if (xp >= 5000) return 50;
    if (xp >= 2000) return 20;
    if (xp >= 1000) return 10;
    if (xp >= 500) return 5;
    return 1;
  }

  String get levelTitle {
    int level = currentLevel;
    if (level >= 50) return 'Legend of Karnataka';
    if (level >= 20) return 'Karnataka Pro';
    if (level >= 10) return 'Adventurer';
    if (level >= 5) return 'Explorer';
    return 'Beginner Traveler';
  }

  double get levelProgress {
    int xp = totalXP;
    if (xp < 500) return xp / 500;
    if (xp < 1000) return (xp - 500) / 500;
    if (xp < 2000) return (xp - 1000) / 1000;
    if (xp < 5000) return (xp - 2000) / 3000;
    return 1.0;
  }

  int get nextLevelXP {
    int xp = totalXP;
    if (xp < 500) return 500;
    if (xp < 1000) return 1000;
    if (xp < 2000) return 2000;
    if (xp < 5000) return 5000;
    return xp;
  }

  int get currentLevelBaseXP {
    int xp = totalXP;
    if (xp < 500) return 0;
    if (xp < 1000) return 500;
    if (xp < 2000) return 1000;
    if (xp < 5000) return 2000;
    return 5000;
  }

  List<Achievement> getAchievementsByCategory(AchievementCategory category) {
    return _achievements.where((a) => a.category == category).toList();
  }

  int getCategoryProgress(AchievementCategory category) {
    return _achievements.where((a) => a.category == category && a.isCompleted).length;
  }

  int getCategoryTotal(AchievementCategory category) {
    return _achievements.where((a) => a.category == category).length;
  }

  // 🔄 Interconnection Logic
  void awardAchievement(String id) {
    final index = _achievements.indexWhere((a) => a.id == id);
    if (index != -1 && _achievements[index].isLocked) {
      final oldLevel = currentLevel;
      
      // Mock logic to "complete" it
      _coins += _achievements[index].coinValue;
      _achievements[index] = Achievement(
        id: _achievements[index].id,
        title: _achievements[index].title,
        description: _achievements[index].description,
        howToUnlock: _achievements[index].howToUnlock,
        icon: _achievements[index].icon,
        currentProgress: _achievements[index].maxProgress,
        maxProgress: _achievements[index].maxProgress,
        isLocked: false,
        xpValue: _achievements[index].xpValue,
        coinValue: _achievements[index].coinValue,
        category: _achievements[index].category,
        rarity: _achievements[index].rarity,
      );

      // Trigger unlock animation
      _unlockController.add(_achievements[index]);

      // Check for Level Up
      final newLevel = currentLevel;
      if (newLevel > oldLevel) {
        _levelUpController.add(newLevel);
      }

      notifyListeners();
    }
  }
}
