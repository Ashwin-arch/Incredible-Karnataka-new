import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/achievement.dart';
import 'glass_card.dart';

class AchievementCard extends StatefulWidget {
  final Achievement achievement;
  final VoidCallback onTap;
  final Animation<double> entryAnimation;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.onTap,
    required this.entryAnimation,
  });

  @override
  State<AchievementCard> createState() => _AchievementCardState();
}

class _AchievementCardState extends State<AchievementCard> with SingleTickerProviderStateMixin {
  late AnimationController _cardController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shakeAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeInOut),
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 5.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 5.0, end: -5.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -5.0, end: 5.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 5.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _cardController, curve: Curves.linear));
  }

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  void _handleTap() async {
    if (widget.achievement.isLocked) {
      await _cardController.forward(from: 0);
      widget.onTap();
    } else {
      await _cardController.forward();
      await _cardController.reverse();
      widget.onTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.achievement;
    final rarityColor = _getRarityColor(a.rarity);

    return AnimatedBuilder(
      animation: Listenable.merge([widget.entryAnimation, _cardController]),
      builder: (context, child) {
        // Category Specific Entry logic
        Widget content = _buildCardContent(a, rarityColor);
        
        // Entry Animations wrap
        content = _applyCategoryEntry(content, a.category);

        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.translate(
            offset: Offset(_shakeAnimation.value, 0),
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              onTap: _handleTap,
              child: Opacity(
                opacity: widget.entryAnimation.value.clamp(0.0, 1.0),
                child: content,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardContent(Achievement a, Color rarityColor) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: a.isLocked 
            ? Colors.white10 
            : rarityColor.withOpacity(0.3 + (_isPressed ? 0.2 : 0.0)),
          width: a.isLocked ? 1 : 2,
        ),
        boxShadow: [
          if (!a.isLocked)
            BoxShadow(
              color: rarityColor.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: -2,
            ),
        ],
      ),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Shine Overlay for Unlocked
            if (!a.isLocked) 
               const ShineEffect(),
            
            // Grayscale logic for badge
            Opacity(
              opacity: a.isLocked ? 0.6 : 1.0,
              child: ColorFiltered(
                colorFilter: a.isLocked 
                  ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
                  : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                child: Center(
                  child: Icon(a.isLocked ? Icons.lock_outline : a.icon, color: rarityColor, size: 24),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              a.title,
              style: GoogleFonts.inter(
                color: a.isLocked ? Colors.white24 : Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _applyCategoryEntry(Widget child, AchievementCategory category) {
    double value = widget.entryAnimation.value;
    switch (category) {
      case AchievementCategory.exploration:
        // Slide Up + Slight Rotation
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Transform.rotate(
            angle: 0.1 * (1 - value),
            child: child,
          ),
        );
      case AchievementCategory.contributions:
        // Scale + Fade 
        return Transform.scale(scale: 0.5 + 0.5 * value, child: child);
      case AchievementCategory.cultureKnowledge:
        // Slow Fade In
        return child; // Opacity is already handled in builder
      case AchievementCategory.travelActivities:
        // Slide from Left + Bounce
        return Transform.translate(
          offset: Offset(-50 * (1 - value), 0),
          child: child,
        );
      default:
        return child;
    }
  }

  Color _getRarityColor(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.bronze: return const Color(0xFFCD7F32);
      case AchievementRarity.silver: return const Color(0xFFC0C0C0);
      case AchievementRarity.gold: return const Color(0xFFFFD700);
    }
  }
}

class ShineEffect extends StatefulWidget {
  const ShineEffect({super.key});

  @override
  State<ShineEffect> createState() => _ShineEffectState();
}

class _ShineEffectState extends State<ShineEffect> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                Colors.white.withOpacity(0.0),
                Colors.white.withOpacity(0.3),
                Colors.white.withOpacity(0.0),
              ],
              stops: const [0.0, 0.5, 1.0],
              begin: Alignment(-2.0 + _controller.value * 4, -0.1),
              end: Alignment(-1.0 + _controller.value * 4, 0.1),
            ).createShader(bounds);
          },
          child: Container(color: Colors.white10),
        );
      },
    );
  }
}
