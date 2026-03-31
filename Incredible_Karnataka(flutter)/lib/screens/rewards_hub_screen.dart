import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../models/achievement.dart';
import '../providers/achievement_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/xp_progress_bar.dart';
import '../widgets/share_sheet.dart';
import '../providers/review_provider.dart';
import 'achievements_screen.dart';

class RewardsHubScreen extends StatefulWidget {
  const RewardsHubScreen({super.key});

  @override
  State<RewardsHubScreen> createState() => _RewardsHubScreenState();
}

class _RewardsHubScreenState extends State<RewardsHubScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AchievementProvider>();
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryContainer.withOpacity(0.15),
                    blurRadius: 100,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ),
          ),
          
          CustomScrollView(
            slivers: [
              _buildSliverHeader(provider),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeController,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 32),
                        _buildHeroStats(provider),
                        const SizedBox(height: 48),
                        _buildSectionHeader("Badges of Honor"),
                        const SizedBox(height: 24),
                        _buildBadgesBento(provider),
                        const SizedBox(height: 48),
                        _buildSectionHeader("Rewards Store"),
                        const SizedBox(height: 24),
                        _buildRewardsStore(provider),
                        const SizedBox(height: 48),
                        _buildSectionHeader("State Elite"),
                        const SizedBox(height: 24),
                        _buildLeaderboard(provider),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(AchievementProvider provider) {
    return SliverAppBar(
      expandedHeight: 0,
      pinned: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.8),
      elevation: 0,
      centerTitle: false,
      title: Text(
        "INCREDIBLE KARNATAKA",
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(LucideIcons.search, color: Theme.of(context).colorScheme.onSurface, size: 20),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
        fontSize: 24,
        letterSpacing: -1,
      ),
    );
  }

  Widget _buildHeroStats(AchievementProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "EXPLORER RANK",
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.secondary,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "LEVEL ${provider.currentLevel}",
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: 64,
            height: 1,
            letterSpacing: -3,
          ),
        ),
        Text(
          provider.levelTitle.toUpperCase(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            fontSize: 14,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 32),
        XPProgressBar(
          progress: provider.levelProgress,
          label: "XP PROGRESS TO LEVEL ${provider.currentLevel + 1}",
          value: "${provider.totalXP.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} / ${provider.nextLevelXP.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}",
        ),
        const SizedBox(height: 40),
        GlassCard(
          padding: const EdgeInsets.all(32),
          hasGoldLeak: true,
          child: Column(
            children: [
              Text(
                "KARNATAKA COINS",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
              ),
              const SizedBox(height: 8),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [AppColors.secondary, AppColors.tertiary],
                ).createShader(bounds),
                child: Text(
                  provider.coins.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},'),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 48,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.star, size: 12, color: AppColors.secondary),
                    const SizedBox(width: 8),
                    Text(
                      "TOP 2% NATIONWIDE",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadgesBento(AchievementProvider provider) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.9, // Slightly taller to accommodate text on small screens
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        final badges = [
          {'title': 'History Buff', 'sub': '12 Heritage Sites', 'icon': LucideIcons.castle, 'color': Colors.purple},
          {'title': 'Beach Hopper', 'sub': '5 Coastlines', 'icon': LucideIcons.sun, 'color': Colors.orange},
          {'title': 'Photographer', 'sub': '50 Moments', 'icon': LucideIcons.camera, 'color': Colors.yellow, 'isNew': true},
          {'title': 'Wilderness King', 'sub': 'Unlock at Lvl 30', 'icon': LucideIcons.trees, 'color': Colors.grey, 'isLocked': true},
        ];
        final badge = badges[index];
        final isLocked = badge['isLocked'] == true;
        
        return GlassCard(
          padding: const EdgeInsets.all(20),
          hasGoldLeak: badge['isNew'] == true,
          child: Opacity(
            opacity: isLocked ? 0.4 : 1.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 52, // Reduced from 64
                  height: 52, // Reduced from 64
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        (badge['color'] as Color).withOpacity(0.8),
                        (badge['color'] as Color).withOpacity(0.3),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: Colors.white.withOpacity(0.1), width: 2),
                    boxShadow: [
                      if (!isLocked)
                        BoxShadow(
                          color: (badge['color'] as Color).withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      isLocked ? LucideIcons.lock : badge['icon'] as IconData,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  (badge['title'] as String).toUpperCase(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  (badge['sub'] as String).toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 8,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRewardsStore(AchievementProvider provider) {
    final vouchers = [
      {
        'title': 'MTR Filter Coffee',
        'sub': 'Heritage Taste',
        'desc': 'Free authentic coffee experience at any MTR outlet across Karnataka.',
        'price': 500,
        'image': 'https://picsum.photos/seed/coffee/200/300',
      },
      {
        'title': 'Cauvery Handicrafts',
        'sub': 'Local Craft',
        'desc': 'Flat 25% off on Sandalwood and Rosewood artifacts storewide.',
        'price': 1200,
        'image': 'https://picsum.photos/seed/craft/200/300',
      },
    ];

    return Column(
      children: vouchers.map((v) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: 140,
        child: GlassCard(
          child: Row(
            children: [
              Container(
                width: 100,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(v['image'] as String),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (v['sub'] as String).toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.secondary,
                          fontSize: 8,
                        ),
                      ),
                      Text(
                        v['title'] as String,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        v['desc'] as String,
                        maxLines: 2,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 10),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                v['price'].toString(),
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppColors.secondary,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(LucideIcons.star, size: 12, color: AppColors.secondary),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              "REDEEM",
                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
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
        ),
      )).toList(),
    );
  }

  Widget _buildLeaderboard(AchievementProvider provider) {
    final list = [
      {'rank': '01', 'name': 'Aditya Rao', 'title': 'Grand Legend', 'xp': '85.4k', 'isGold': true},
      {'rank': '02', 'name': 'Priya Shetty', 'title': 'Master Voyager', 'xp': '72.1k'},
      {'rank': '03', 'name': 'Vikram Hegde', 'title': 'Master Voyager', 'xp': '68.9k'},
      {'rank': '142', 'name': 'Rohan (You)', 'title': 'District Starter', 'xp': '12.5k', 'isMe': true},
    ];

    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: list.map((u) => Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: u['isMe'] == true ? AppColors.primaryContainer.withOpacity(0.1) : Colors.transparent,
            border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  u['rank'] as String,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: 16,
                    color: u['isGold'] == true ? AppColors.secondary : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.surfaceHigh,
                child: Text((u['name'] as String)[0]),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      u['name'] as String,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14),
                    ),
                    Text(
                      (u['title'] as String).toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 8,
                        color: u['isMe'] == true ? AppColors.primaryContainer : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    u['xp'] as String,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 14),
                  ),
                  Text(
                    "XP",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 8,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }
}
