import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/achievement.dart';

class UnlockPopup extends StatefulWidget {
  final Achievement achievement;
  final VoidCallback onDismiss;

  const UnlockPopup({
    super.key,
    required this.achievement,
    required this.onDismiss,
  });

  @override
  State<UnlockPopup> createState() => _UnlockPopupState();
}

class _UnlockPopupState extends State<UnlockPopup> with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  
  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.2).chain(CurveTween(curve: Curves.easeOutBack)), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)), weight: 30),
    ]).animate(_scaleController);

    _startSequence();
  }

  void _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _scaleController.forward();
    _confettiController.play();
    
    // Auto dismiss after 3 seconds
    await Future.delayed(const Duration(seconds: 4));
    if (mounted) widget.onDismiss();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rarityColor = _getRarityColor(widget.achievement.rarity);

    return Material(
      color: Colors.black54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Confetti
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: [rarityColor, Colors.white, Colors.orange, const Color(0xFFFFD700)],
            numberOfParticles: 30,
            gravity: 0.2,
          ),

          // Content
          ScaleTransition(
            scale: _scaleAnimation,
            child: GestureDetector(
              onTap: widget.onDismiss,
              child: Container(
                width: 300,
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D25),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: rarityColor.withOpacity(0.5), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: rarityColor.withOpacity(0.4),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "ACHIEVEMENT UNLOCKED!",
                        style: GoogleFonts.dmMono(
                          color: rarityColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Badge Icon with Shine
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: rarityColor.withOpacity(0.1),
                          border: Border.all(color: rarityColor.withOpacity(0.3), width: 2),
                        ),
                        child: Icon(widget.achievement.icon, size: 50, color: rarityColor),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        widget.achievement.title,
                        style: GoogleFonts.playfairDisplay(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.achievement.description,
                        style: GoogleFonts.inter(color: Colors.white70, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      // XP Counter
                      TweenAnimationBuilder<int>(
                        duration: const Duration(seconds: 1),
                        tween: IntTween(begin: 0, end: widget.achievement.xpValue),
                        builder: (context, value, child) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF58220).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "+$value XP EARNED",
                              style: GoogleFonts.dmMono(
                                color: const Color(0xFFF58220),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(LucideIcons.coins, color: Color(0xFFFFD700), size: 16),
                          const SizedBox(width: 8),
                          Text(
                            "+${widget.achievement.coinValue} Coins",
                            style: GoogleFonts.dmMono(color: Colors.white60, fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRarityColor(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.bronze: return const Color(0xFFCD7F32);
      case AchievementRarity.silver: return const Color(0xFFC0C0C0);
      case AchievementRarity.gold: return const Color(0xFFFFD700);
    }
  }
}
