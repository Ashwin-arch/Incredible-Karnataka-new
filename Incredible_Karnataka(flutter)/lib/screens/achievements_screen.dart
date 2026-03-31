import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../models/achievement.dart';
import '../providers/achievement_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/achievement_card.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _gridController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: AchievementCategory.values.length, vsync: this);
    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _gridController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _gridController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AchievementProvider>();
    const bgColor = Color(0xFF090B10);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          "COLLECTED BADGES",
          style: GoogleFonts.dmMono(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: const Color(0xFF00E5FF),
          unselectedLabelColor: Colors.white38,
          indicatorColor: const Color(0xFF00E5FF),
          onTap: (index) {
            _gridController.reset();
            _gridController.forward();
          },
          tabs: AchievementCategory.values.map((cat) {
            return Tab(text: _getCategoryName(cat).toUpperCase());
          }).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: AchievementCategory.values.map((cat) {
          return _buildCategoryGrid(provider, cat);
        }).toList(),
      ),
    );
  }

  Widget _buildCategoryGrid(AchievementProvider provider, AchievementCategory category) {
    final achievements = provider.getAchievementsByCategory(category);
    
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final a = achievements[index];
        final animation = CurvedAnimation(
          parent: _gridController,
          curve: Interval(
            (index / achievements.length).clamp(0.0, 1.0),
            1.0,
            curve: Curves.easeOutBack,
          ),
        );

        return AchievementCard(
          achievement: a,
          entryAnimation: animation,
          onTap: () => _showBadgeDetails(context, a),
        );
      },
    );
  }

  void _showBadgeDetails(BuildContext context, Achievement a) {
    final rarityColor = _getRarityColor(a.rarity);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Color(0xFF0F1219),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),
        child: Stack(
          children: [
            // Particle Effect for Completed Badges
            if (!a.isLocked)
              Positioned.fill(
                child: IgnorePointer(
                  child: TweenAnimationBuilder(
                    duration: const Duration(seconds: 2),
                    tween: Tween<double>(begin: 0, end: 1),
                    builder: (context, double value, child) {
                      return CustomPaint(
                        painter: ParticlePainter(value, rarityColor),
                      );
                    },
                  ),
                ),
              ),
            // Background Glow
            Positioned(
              top: -100,
              left: MediaQuery.of(context).size.width / 2 - 150,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: rarityColor.withOpacity(0.1),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 28),
                          // Large Animated Icon
                          TweenAnimationBuilder(
                            duration: const Duration(milliseconds: 600),
                            tween: Tween<double>(begin: 0, end: 1),
                            curve: Curves.elasticOut,
                            builder: (context, double value, child) {
                              return Transform.scale(
                                scale: value,
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: a.isLocked ? Colors.white.withOpacity(0.05) : rarityColor.withOpacity(0.15),
                                    border: Border.all(color: rarityColor.withOpacity(0.4), width: 3),
                                    boxShadow: [
                                      if (!a.isLocked)
                                        BoxShadow(
                                          color: rarityColor.withOpacity(0.3),
                                          blurRadius: 30,
                                          spreadRadius: 5,
                                        ),
                                    ],
                                  ),
                                  child: Icon(
                                    a.isLocked ? Icons.lock_outline : a.icon,
                                    color: a.isLocked ? Colors.white54 : rarityColor,
                                    size: 50,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 32),
                          Text(
                            a.title,
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: rarityColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: rarityColor.withOpacity(0.3)),
                            ),
                            child: Text(
                              "${a.rarity.name.toUpperCase()} ACHIEVEMENT",
                              style: GoogleFonts.dmMono(
                                color: rarityColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            a.description,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              color: Colors.white70,
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "HOW TO UNLOCK",
                                  style: GoogleFonts.dmMono(
                                    color: const Color(0xFF00E5FF),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  a.howToUnlock,
                                  style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                                ),
                                const Divider(height: 32, color: Colors.white10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildRewardBadge(LucideIcons.zap, "${a.xpValue} XP", const Color(0xFFF58220)),
                                    _buildRewardBadge(LucideIcons.coins, "${a.coinValue} Coins", const Color(0xFFFFD700)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 0,
                      ),
                      child: Text(
                        "DONE",
                        style: GoogleFonts.dmMono(fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardBadge(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.dmMono(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getRarityColor(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.bronze:
        return const Color(0xFFCD7F32);
      case AchievementRarity.silver:
        return const Color(0xFFC0C0C0);
      case AchievementRarity.gold:
        return const Color(0xFFFFD700);
    }
  }

  String _getCategoryName(AchievementCategory category) {
    switch (category) {
      case AchievementCategory.exploration: return "Exploration";
      case AchievementCategory.contributions: return "Contribution";
      case AchievementCategory.cultureKnowledge: return "Culture";
      case AchievementCategory.travelActivities: return "Activity";
      case AchievementCategory.engagement: return "Engage";
      case AchievementCategory.special: return "Special";
      case AchievementCategory.levelBased: return "Levels";
    }
  }
}

class ParticlePainter extends CustomPainter {
  final double progress;
  final Color color;
  final List<Offset> offsets;

  ParticlePainter(this.progress, this.color)
      : offsets = List.generate(
          20,
          (i) => Offset(
            (i * 137.5) % 1.0, // pseudo-random distribution
            (i * 224.7) % 1.0,
          ),
        );

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withOpacity((1 - progress).clamp(0, 1));
    for (var offset in offsets) {
      final p = Offset(
        offset.dx * size.width,
        offset.dy * size.height * (1 - progress),
      );
      canvas.drawCircle(p, 2 + progress * 4, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

