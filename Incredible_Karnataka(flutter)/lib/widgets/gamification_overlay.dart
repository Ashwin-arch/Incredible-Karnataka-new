import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/achievement_provider.dart';
import '../models/achievement.dart';
import 'unlock_popup.dart';
import 'level_up_widget.dart';

class GamificationOverlay extends StatefulWidget {
  final Widget child;

  const GamificationOverlay({super.key, required this.child});

  @override
  State<GamificationOverlay> createState() => _GamificationOverlayState();
}

class _GamificationOverlayState extends State<GamificationOverlay> {
  Achievement? _currentUnlock;
  int? _currentLevelUp;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AchievementProvider>();
    
    provider.onAchievementUnlocked.listen((achievement) {
      if (mounted) {
        setState(() {
          _currentUnlock = achievement;
        });
      }
    });

    provider.onLevelUp.listen((level) {
      if (mounted) {
        setState(() {
          _currentLevelUp = level;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_currentUnlock != null)
          UnlockPopup(
            achievement: _currentUnlock!,
            onDismiss: () => setState(() => _currentUnlock = null),
          ),
        if (_currentLevelUp != null)
          LevelUpWidget(
            level: _currentLevelUp!,
            onDismiss: () => setState(() => _currentLevelUp = null),
          ),
      ],
    );
  }
}
