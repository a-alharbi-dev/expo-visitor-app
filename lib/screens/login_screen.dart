import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'home_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthService();

  bool _loading = false;

  late AnimationController _intro;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  late Animation<double> _cardFade;
  late Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    Animation<double> interval(double b, double e, Curve c) =>
        CurvedAnimation(parent: _intro, curve: Interval(b, e, curve: c));

    _headerFade = interval(0.0, 0.55, Curves.easeOut);
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(interval(0.0, 0.6, Curves.easeOutCubic));

    _cardFade = interval(0.30, 1.0, Curves.easeOut);
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(interval(0.30, 1.0, Curves.easeOutCubic));

    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _auth.login(_email.text, _password.text);

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeShell()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        showMessage(context, AuthService.messageFor(e));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgot() async {
    final err = Validators.email(_email.text);

    if (err != null) {
      showMessage(context, 'Enter your email first');
      return;
    }

    try {
      await _auth.sendPasswordReset(_email.text);
      if (mounted) {
        showMessage(context, 'Password reset email sent');
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, AuthService.messageFor(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      body: Stack(
        children: [
          // خلفية الهيدر ثابتة خلف السكرول
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 350,
            child: ClipRect(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF021F1C),
                            AppColors.dark,
                            Color(0xFF087456),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // توهج ذهبي ناعم
                  Positioned(
                    top: -60,
                    right: -80,
                    child: IgnorePointer(
                      child: Container(
                        width: 300,
                        height: 300,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.gold.withValues(alpha: 0.20),
                              AppColors.gold.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Positioned(
                    top: -85,
                    right: -65,
                    child: _GoldGeometry(size: 250),
                  ),

                  Positioned(
                    bottom: -80,
                    left: -80,
                    child: IgnorePointer(
                      child: Transform.rotate(
                        angle: math.pi / 4,
                        child: Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.22),
                              width: 1.2,
                            ),
                            borderRadius: BorderRadius.circular(42),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // خلفية سفلية بلون الكريم عشان ما يطلع فراغ عند السحب
          Positioned.fill(
            top: 320,
            child: Container(color: AppColors.cream),
          ),

          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // ================= HEADER =================
                  FadeTransition(
                    opacity: _headerFade,
                    child: SlideTransition(
                      position: _headerSlide,
                      child: SizedBox(
                        height: 300,
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(25, 12, 25, 50),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _HeaderBackButton(
                                    onTap: () => Navigator.maybePop(context),
                                  ),
                                  const ExpoLogo(light: true),
                                ],
                              ),

                              const Spacer(),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color:
                                        AppColors.gold.withValues(alpha: 0.60),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.auto_awesome,
                                      size: 13,
                                      color: AppColors.gold,
                                    ),
                                    SizedBox(width: 7),
                                    Text(
                                      'YOUR EXPO JOURNEY',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.9,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Welcome',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 39,
                                  height: 1.05,
                                  fontWeight: FontWeight.w300,
                                  letterSpacing: -1.2,
                                ),
                              ),

                              ShaderMask(
                                shaderCallback: (bounds) =>
                                    const LinearGradient(
                                  colors: [
                                    Color(0xFFF3E3BC),
                                    AppColors.gold,
                                  ],
                                ).createShader(bounds),
                                child: const Text(
                                  'back.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 44,
                                    height: 1.05,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1.5,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 9),

                              Text(
                                'Your next extraordinary experience starts here.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.80),
                                  fontSize: 12.5,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ================= FORM CARD =================
                  FadeTransition(
                    opacity: _cardFade,
                    child: SlideTransition(
                      position: _cardSlide,
                      child: Transform.translate(
                        offset: const Offset(0, -28),
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: AppColors.line.withValues(alpha: 0.6),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.10),
                                blurRadius: 40,
                                offset: const Offset(0, 16),
                              ),
                              BoxShadow(
                                color: AppColors.gold.withValues(alpha: 0.08),
                                blurRadius: 30,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _form,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Text(
                                      'Sign in',
                                      style: TextStyle(
                                        color: AppColors.ink,
                                        fontSize: 25,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.6,
                                      ),
                                    ),
                                    Spacer(),
                                    _SecureBadge(),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                const Text(
                                  'Enter your details to continue your journey.',
                                  style: TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12.5,
                                    height: 1.5,
                                  ),
                                ),

                                const SizedBox(height: 26),

                                ExpoTextField(
                                  label: 'EMAIL ADDRESS',
                                  hint: 'you@example.com',
                                  controller: _email,
                                  keyboard: TextInputType.emailAddress,
                                  validator: Validators.email,
                                ),

                                const SizedBox(height: 20),

                                ExpoTextField(
                                  label: 'PASSWORD',
                                  hint: 'Enter your password',
                                  controller: _password,
                                  obscure: true,
                                  validator: Validators.password,
                                ),

                                const SizedBox(height: 8),

                                Align(
                                  alignment: Alignment.centerRight,
                                  child: InkWell(
                                    onTap: _forgot,
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.mint
                                            .withValues(alpha: 0.55),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        'Forgot password?',
                                        style: TextStyle(
                                          color: AppColors.dark,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // Main action
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(17),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.dark
                                            .withValues(alpha: 0.20),
                                        blurRadius: 22,
                                        offset: const Offset(0, 9),
                                      ),
                                    ],
                                  ),
                                  child: PrimaryButton(
                                    label: 'Log in to your account',
                                    loading: _loading,
                                    onPressed: _submit,
                                  ),
                                ),

                                const SizedBox(height: 26),

                                // Divider
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: AppColors.line,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 13,
                                      ),
                                      child: Text(
                                        'NEW TO EXPO?',
                                        style: TextStyle(
                                          color: AppColors.muted
                                              .withValues(alpha: 0.9),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: AppColors.line,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 18),

                                // Register action
                                SizedBox(
                                  width: double.infinity,
                                  height: 53,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const RegisterScreen(),
                                        ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.dark,
                                      backgroundColor: AppColors.mint
                                          .withValues(alpha: 0.25),
                                      side: BorderSide(
                                        color: AppColors.dark
                                            .withValues(alpha: 0.30),
                                        width: 1.1,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.person_add_alt_1_rounded,
                                          size: 18,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          'Create a visitor account',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ================= FOOTER =================
                  Container(
                    width: double.infinity,
                    color: AppColors.cream,
                    padding: const EdgeInsets.only(bottom: 30),
                    child: Transform.translate(
                      offset: const Offset(0, -6),
                      child: Center(
                        child: Column(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 22,
                                  height: 1.5,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.gold.withValues(alpha: 0.0),
                                        AppColors.gold,
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: const BoxDecoration(
                                    color: AppColors.gold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 22,
                                  height: 1.5,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.gold,
                                        AppColors.gold.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'EXPO 2030 RIYADH',
                              style: TextStyle(
                                color: AppColors.dark,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.1,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'A WORLD OF DIFFERENCE',
                              style: TextStyle(
                                color: AppColors.muted.withValues(alpha: 0.85),
                                fontSize: 8,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldGeometry extends StatelessWidget {
  final double size;

  const _GoldGeometry({required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: math.pi / 4,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.32),
              width: 1.3,
            ),
            borderRadius: BorderRadius.circular(48),
          ),
          child: Center(
            child: Container(
              width: size * 0.72,
              height: size * 0.72,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.20),
                ),
                borderRadius: BorderRadius.circular(38),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _HeaderBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: CircleBorder(
        side: BorderSide(
          color: Colors.white.withValues(alpha: 0.30),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
      ),
    );
  }
}

class _SecureBadge extends StatelessWidget {
  const _SecureBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 13,
            color: AppColors.dark,
          ),
          SizedBox(width: 5),
          Text(
            'SECURE LOGIN',
            style: TextStyle(
              color: AppColors.dark,
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}