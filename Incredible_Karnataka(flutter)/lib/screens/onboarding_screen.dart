import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'auth_screen.dart';
import '../core/theme.dart';
import '../widgets/glass_card.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  int _slide = 0;
  late AnimationController _slideCtrl;
  late Animation<double> _iconFade;
  late Animation<double> _iconScale;
  late Animation<double> _textFade;

  final _slides = const [
    _OnboardingSlide(
      icon: LucideIcons.gem,
      title: 'Hidden Gems',
      subtitle: 'Uncover the sacred artisanal crafts and forgotten architectural wonders of our land.',
      color: AppColors.tertiary,
    ),
    _OnboardingSlide(
      icon: LucideIcons.map,
      title: 'Hyperlocal Map',
      subtitle: 'Navigate through cinematic layers of culture, tradition, and living heritage.',
      color: AppColors.primaryContainer,
    ),
    _OnboardingSlide(
      icon: LucideIcons.bot,
      title: 'Meet Saavitri',
      subtitle: 'Your Karnataka AI companion. She teaches, guides, and tells stories — not just itineraries.',
      color: AppColors.orange,
    ),
    _OnboardingSlide(
      icon: LucideIcons.trophy,
      title: 'Royal Rewards',
      subtitle: 'Unlock exclusive experiences and collect digital honors as you traverse the state.',
      color: AppColors.secondary,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _iconFade = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _slideCtrl, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );
    _iconScale = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _slideCtrl, curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack)),
    );
    _textFade = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _slideCtrl, curve: const Interval(0.3, 1.0, curve: Curves.easeOut)),
    );
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  void _goToSlide(int index) {
    _slideCtrl.reset();
    setState(() => _slide = index);
    _slideCtrl.forward();
  }

  void _next() {
    if (_slide < _slides.length - 1) {
      _goToSlide(_slide + 1);
    } else {
      _navigateToAuth();
    }
  }

  void _navigateToAuth() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const AuthScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _slides[_slide];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A0A2E), Color(0xFF0D0618), Color(0xFF05020A)],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: Skip
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: _navigateToAuth,
                      icon: const Icon(LucideIcons.chevronRight, size: 14, color: Color(0xFFB89EC4)),
                      label: Text(
                        'Skip',
                        style: GoogleFonts.outfit(
                          color: const Color(0xFFB89EC4),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Slide content
              Expanded(
                child: AnimatedBuilder(
                  animation: _slideCtrl,
                  builder: (context, child) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon glow card
                        FadeTransition(
                          opacity: _iconFade,
                          child: ScaleTransition(
                            scale: _iconScale,
                            child: GlassCard(
                              borderRadius: 48,
                              hasGoldLeak: true,
                              padding: const EdgeInsets.all(40),
                              child: Icon(current.icon, size: 80, color: current.color),
                            ),
                          ),
                        ),
                        const SizedBox(height: 60),

                        // Title + subtitle
                        FadeTransition(
                          opacity: _textFade,
                          child: Column(
                            children: [
                              Text(
                                current.title.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                  fontSize: 42,
                                  height: 0.9,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                current.subtitle,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.text.withOpacity(0.7),
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final isActive = i == _slide;
                  return GestureDetector(
                    onTap: () => _goToSlide(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: isActive ? 32 : 8,
                      height: 4,
                      decoration: BoxDecoration(
                        gradient: isActive ? AppColors.gradRajyotsava : null,
                        color: isActive ? null : AppColors.text.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 40),

              // CTA button
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 60),
                child: GestureDetector(
                  onTap: _next,
                  child: Container(
                    width: double.infinity,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradRajyotsava,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.orange.withOpacity(0.5),
                          blurRadius: 32,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          (_slide < _slides.length - 1 ? 'CONTINUE' : 'START EXPLORING').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(LucideIcons.arrowRight, color: Colors.white, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}
