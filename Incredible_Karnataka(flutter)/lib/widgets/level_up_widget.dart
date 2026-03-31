import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:lucide_icons/lucide_icons.dart';

class LevelUpWidget extends StatefulWidget {
  final int level;
  final VoidCallback onDismiss;

  const LevelUpWidget({
    super.key,
    required this.level,
    required this.onDismiss,
  });

  @override
  State<LevelUpWidget> createState() => _LevelUpWidgetState();
}

class _LevelUpWidgetState extends State<LevelUpWidget> with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _pulseController;
  
  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    _startSequence();
  }

  void _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _confettiController.play();
    
    // Auto dismiss after 4 seconds
    await Future.delayed(const Duration(seconds: 4));
    if (mounted) widget.onDismiss();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF00E5FF);
    const goldColor = Color(0xFFFFD700);

    return Material(
      color: Colors.black.withOpacity(0.8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Confetti
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: [accentColor, goldColor, Colors.white, Colors.orange],
            numberOfParticles: 50,
            gravity: 0.1,
          ),

          // Content
          SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 800),
                  tween: Tween(begin: 0.0, end: 1.0),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: child,
                    );
                  },
                  child: Column(
                    children: [
                      Text(
                        "LEVEL UP!",
                        style: GoogleFonts.syne(
                          color: goldColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 48,
                          letterSpacing: 4,
                          shadows: [
                            Shadow(color: goldColor.withOpacity(0.5), blurRadius: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: accentColor.withOpacity(0.1 + 0.1 * _pulseController.value),
                                  boxShadow: [
                                    BoxShadow(
                                      color: accentColor.withOpacity(0.3 * _pulseController.value),
                                      blurRadius: 30,
                                      spreadRadius: 10 * _pulseController.value,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          Container(
                            width: 110,
                            height: 110,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [goldColor, Color(0xFFF58220)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                widget.level.toString(),
                                style: GoogleFonts.outfit(
                                  color: Colors.black,
                                  fontSize: 48,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),
                Text(
                  "You've reached a new milestone!",
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  "Your journey becomes even more incredible.",
                  style: GoogleFonts.inter(color: Colors.white38, fontSize: 14),
                ),
                const SizedBox(height: 60),
                ElevatedButton(
                  onPressed: widget.onDismiss,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text(
                    "CONTINUE EXPLORING",
                    style: GoogleFonts.dmMono(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
