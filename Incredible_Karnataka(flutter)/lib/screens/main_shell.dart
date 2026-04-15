import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../core/translations.dart';
import 'explore_screen.dart';
import 'hidden_gems_screen.dart';
import 'ai_pan_screen.dart';
import 'saved_screen.dart';
import 'rewards_hub_screen.dart';
import 'profile_screen.dart';
import 'video_feed_screen.dart';
import 'video_upload_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ExploreScreen(),
    const VideoFeedScreen(),
    const HiddenGemsScreen(),
    const AIPanScreen(),
    const ProfileScreen(),
  ];

  void _showCreateBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1B1B1B),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 20),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
                child: Row(
                  children: [
                    Text("Create", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    const Spacer(),
                    IconButton(icon: const Icon(LucideIcons.x, color: Colors.white), onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
              _buildCreateOption(LucideIcons.zap, "Create a Short", () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const VideoUploadScreen()));
              }),
              _buildCreateOption(LucideIcons.upload, "Upload a video", () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const VideoUploadScreen()));
              }),
              _buildCreateOption(LucideIcons.radio, "Go live", () {
                 Navigator.pop(context);
              }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreateOption(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
      title: Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tp = Provider.of<TranslationProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          _screens[_currentIndex],
          _buildFloatingDock(tp, isDark),
        ],
      ),
    );
  }

  Widget _buildFloatingDock(TranslationProvider tp, bool isDark) {
    return Positioned(
      bottom: 24, // Stitch-inspired margin
      left: 20,
      right: 20,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 64, // Scaled down for mobile
            decoration: BoxDecoration(
              color: isDark ? AppColors.background.withOpacity(0.6) : Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? AppColors.secondary.withOpacity(0.2) : AppColors.orange.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDockItem(0, LucideIcons.compass, tp.translate('explore')),
                _buildDockItem(2, LucideIcons.map, tp.translate('hiddenGems')),
                _buildDockItem(1, LucideIcons.play, 'Videos'),
                _buildDockItem(3, LucideIcons.sparkles, 'AI Pan'),
                _buildDockItem(4, LucideIcons.user, tp.translate('profile')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCreateDockItem() {
    return GestureDetector(
      onTap: _showCreateBottomSheet,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        child: const Icon(LucideIcons.plus, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildDockItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.gradRajyotsava : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected 
                  ? Colors.white 
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              size: 22,
            ),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
