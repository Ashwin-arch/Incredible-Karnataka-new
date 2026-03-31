import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/translations.dart';
import '../providers/theme_provider.dart';
import '../providers/achievement_provider.dart';
import '../models/achievement.dart';
import 'achievements_screen.dart';
import 'rewards_hub_screen.dart';
import '../providers/auth_provider.dart';
import 'onboarding_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = Provider.of<TranslationProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final achievementProvider = Provider.of<AchievementProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF110B19) : Colors.grey[50], // Theme-aware background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Profile',
          style: GoogleFonts.outfit(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? LucideIcons.sun : LucideIcons.moon,
              color: isDark ? Colors.white : Colors.black87,
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            _buildProfileHeader(isDark: isDark, userName: auth.user?['name'] ?? 'Explorer'),
            const SizedBox(height: 24),
            _buildStatsCards(isDark, achievementProvider),
            const SizedBox(height: 24),
            _buildSettingsItem(
              LucideIcons.medal, 
              'Badge Collection', 
              '${achievementProvider.achievements.where((a) => !a.isLocked).length} badges earned',
              isDark: isDark,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AchievementsScreen()),
              ),
            ),
            _buildSettingsItem(
              LucideIcons.zap, 
              'Journey Rewards Hub', 
              'Level ${achievementProvider.currentLevel} · ${achievementProvider.coins} Coins',
              isDark: isDark,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RewardsHubScreen()),
              ),
            ),
            _buildSettingsItem(LucideIcons.messageSquare, 'My Reviews', '8 reviews written', isDark: isDark),
            _buildLanguageSection(tp, context, isDark),
            _buildSettingsItem(LucideIcons.bell, 'Notifications', 'Enabled', isDark: isDark),
            _buildSettingsItem(LucideIcons.info, 'About Incredible Karnataka', 'v1.0.0', isDark: isDark),
            _buildSettingsItem(
              LucideIcons.logOut, 
              'Log Out', 
              'Securely end your session', 
              isDark: isDark,
              onTap: () {
                auth.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                  (route) => false,
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader({bool isDark = true, String userName = 'Explorer'}) {
    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFFFDBA74),
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFFFFC66D), Color(0xFFF58220)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Icon(LucideIcons.user, size: 40, color: Color(0xFF431407)),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userName,
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Karnataka Adventurer',
                style: TextStyle(
                  color: isDark ? Colors.white.withOpacity(0.5) : Colors.black54,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF58220).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(LucideIcons.star, color: Color(0xFFF58220), size: 12),
                    SizedBox(width: 4),
                    Text(
                      'Premium Explorer',
                      style: TextStyle(
                        color: Color(0xFFF58220),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildStatsCards(bool isDark, AchievementProvider achievementProvider) {
    return Row(
      children: [
        Expanded(child: _buildStatCard(LucideIcons.map, achievementProvider.placesVisited.toString(), 'Visited', isDark)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard(LucideIcons.star, '8', 'Reviews', isDark)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard(LucideIcons.coins, achievementProvider.coins.toString(), 'Coins', isDark)),
      ],
    );
  }

  Widget _buildStatCard(IconData icon, String count, String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E152A) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.05)),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFF58220), size: 24),
          const SizedBox(height: 12),
          Text(
            count,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFF58220),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isDark ? Colors.white.withOpacity(0.4) : Colors.black54, 
              fontSize: 11
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(IconData icon, String title, String subtitle, {VoidCallback? onTap, bool isDark = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E152A) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.05)),
            boxShadow: isDark ? null : [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFF58220), size: 24),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: isDark ? Colors.white.withOpacity(0.5) : Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                LucideIcons.chevronRight, 
                color: isDark ? Colors.white.withOpacity(0.3) : Colors.black26, 
                size: 20
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSection(TranslationProvider tp, BuildContext context, bool isDark) {
    String currentLanguageStr = 'English';
    if (tp.currentLang == 'hi') {
      currentLanguageStr = 'Hindi';
    } else if (tp.currentLang == 'kn') {
      currentLanguageStr = 'Kannada';
    }

    return _buildSettingsItem(
      LucideIcons.globe, 
      'Language', 
      currentLanguageStr,
      isDark: isDark,
      onTap: () {
        if (tp.currentLang == 'en') {
          tp.setLang('kn');
        } else if (tp.currentLang == 'kn') {
          tp.setLang('hi');
        } else {
          tp.setLang('en');
        }
      }
    );
  }
}
