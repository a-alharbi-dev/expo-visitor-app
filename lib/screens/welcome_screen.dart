
import 'dart:ui';
import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _introController;
  late AnimationController _floatController;
  late AnimationController _glowController;

  late Animation<double> _badgeFade;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _dividerFade;
  late Animation<double> _cardFade;
  late Animation<Offset> _cardSlide;

  static const Color forest = Color(0xFF064E3B);
  static const Color emerald = Color(0xFF10A878);
  static const Color gold = Color(0xFFD6B878);
  static const Color deepGreen = Color(0xFF032F2E);

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    Animation<double> interval(
      double begin,
      double end,
      Curve curve,
    ) {
      return CurvedAnimation(
        parent: _introController,
        curve: Interval(begin, end, curve: curve),
      );
    }

    _badgeFade = interval(0.0, 0.35, Curves.easeOut);
    _logoFade = interval(0.10, 0.50, Curves.easeOut);

    _logoScale = Tween<double>(
      begin: 0.82,
      end: 1.0,
    ).animate(
      interval(0.10, 0.60, Curves.easeOutBack),
    );

    _dividerFade = interval(0.40, 0.70, Curves.easeOut);
    _cardFade = interval(0.45, 1.0, Curves.easeOut);

    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      interval(0.45, 1.0, Curves.easeOutCubic),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);

    _introController.forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    _floatController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _openRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RegisterScreen(),
      ),
    );
  }

  void _openLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  Widget _glow({
    required double size,
    required Color color,
    required double alpha,
  }) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _expoLogo() {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            0,
            -5 * _floatController.value,
          ),
          child: child,
        );
      },
      child: FadeTransition(
        opacity: _logoFade,
        child: ScaleTransition(
          scale: _logoScale,
          child: SizedBox(
            width: 300,
            height: 205,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Soft golden ambient glow
                AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, _) {
                    final t = _glowController.value;

                    return Container(
                      width: 290,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            gold.withValues(
                              alpha: 0.15 + (t * 0.07),
                            ),
                            gold.withValues(alpha: 0.045),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.48, 1.0],
                        ),
                      ),
                    );
                  },
                ),

                // Subtle decorative golden circle
                Container(
                  width: 240,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: gold.withValues(alpha: 0.16),
                      width: 0.8,
                    ),
                  ),
                ),

                // Transparent Expo logo
                Image.asset(
                  'assets/images/expo-logo-white.png',
                  width: 320,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint('LOGO IMAGE ERROR: $error');

                    return const Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.white,
                      size: 45,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _locationBadge() {
    return FadeTransition(
      opacity: _badgeFade,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 12,
            sigmaY: 12,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: gold.withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_rounded,
                  color: gold,
                  size: 15,
                ),
                SizedBox(width: 8),
                Text(
                  'RIYADH  •  SAUDI ARABIA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 2.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _goldDivider() {
    return FadeTransition(
      opacity: _dividerFade,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 1.2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  gold.withValues(alpha: 0),
                  gold,
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: gold,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: gold.withValues(alpha: 0.6),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 44,
            height: 1.2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  gold,
                  gold.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcomeCard() {
    return SlideTransition(
      position: _cardSlide,
      child: FadeTransition(
        opacity: _cardFade,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 18,
              sigmaY: 18,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                24,
                30,
                24,
                22,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF164D43).withValues(alpha: 0.70),
                    deepGreen.withValues(alpha: 0.83),
                  ],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: gold.withValues(alpha: 0.28),
                  width: 0.9,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 30,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) {
                      return const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white,
                          Color(0xFFF3E3BC),
                        ],
                      ).createShader(bounds);
                    },
                    child: const Text(
                      'A WORLD OF\nPOSSIBILITIES',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 33,
                        height: 1.18,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    'Welcome to Expo 2030 Riyadh',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: gold,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Discover extraordinary experiences, '
                    'explore inspiring ideas, and create '
                    'memorable moments.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.84),
                      fontSize: 13,
                      height: 1.75,
                      letterSpacing: 0.15,
                    ),
                  ),

                  const SizedBox(height: 26),

                  _GetStartedButton(
                    onPressed: _openRegister,
                  ),

                  const SizedBox(height: 10),

                  TextButton(
                    onPressed: _openLogin,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 13),
                        children: [
                          TextSpan(
                            text: 'Already have an account? ',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.80),
                            ),
                          ),
                          const TextSpan(
                            text: 'Log in',
                            style: TextStyle(
                              color: gold,
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.underline,
                              decorationColor: gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'FORESIGHT FOR TOMORROW',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.50),
                      fontSize: 9,
                      letterSpacing: 3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: deepGreen,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Existing background image
          Image.asset(
            'assets/images/welcome-expo.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              debugPrint('BACKGROUND IMAGE ERROR: $error');
              return Container(color: forest);
            },
          ),

          // Cinematic dark overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF001C18).withValues(alpha: 0.32),
                  Colors.transparent,
                  forest.withValues(alpha: 0.48),
                  deepGreen.withValues(alpha: 0.96),
                ],
                stops: const [0.0, 0.25, 0.58, 1.0],
              ),
            ),
          ),

          // Golden ambient light
          Positioned(
            top: 40,
            right: -150,
            child: AnimatedBuilder(
              animation: _glowController,
              builder: (context, _) {
                return _glow(
                  size: 380,
                  color: gold,
                  alpha: 0.12 + (_glowController.value * 0.10),
                );
              },
            ),
          ),

          // Emerald bottom light
          Positioned(
            bottom: -170,
            left: -150,
            child: AnimatedBuilder(
              animation: _glowController,
              builder: (context, _) {
                return _glow(
                  size: 420,
                  color: emerald,
                  alpha: 0.24 - (_glowController.value * 0.07),
                );
              },
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        24,
                        20,
                        24,
                        20,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [

                              Column(
                                children: [
                                  const SizedBox(height: 80),

                                  _expoLogo(),

                                  const SizedBox(height: 12),

                                  _goldDivider(),
                                ],
                              ),

                            ],
                          ),

                          const SizedBox(height: 32),

                          _welcomeCard(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GetStartedButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _GetStartedButton({
    required this.onPressed,
  });

  @override
  State<_GetStartedButton> createState() => _GetStartedButtonState();
}

class _GetStartedButtonState extends State<_GetStartedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _arrowController;

  static const Color emerald = Color(0xFF10A878);

  @override
  void initState() {
    super.initState();

    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _arrowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF25D09A),
              Color(0xFF087B55),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: emerald.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: widget.onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Get Started',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(width: 12),
              AnimatedBuilder(
                animation: _arrowController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                      4 * _arrowController.value,
                      0,
                    ),
                    child: child,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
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
