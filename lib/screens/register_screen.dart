import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'interests_screen.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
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
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _auth.register(
        _name.text.trim(),
        _email.text.trim(),
        _password.text,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const InterestsScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      showMessage(context, AuthService.messageFor(e));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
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
            height: 330,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF021F1C),
                    AppColors.dark,
                    Color(0xFF08745A),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 330,
            child: _GoldGeometry(),
          ),

          // خلفية سفلية بلون الكريم عشان ما يطلع فراغ عند السحب
          Positioned.fill(
            top: 300,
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
                        height: 270,
                        child: Stack(
                          children: [
                            Positioned(
                              top: 16,
                              left: 22,
                              child: _HeaderBackButton(
                                onTap: () => Navigator.maybePop(context),
                              ),
                            ),
                            const Positioned(
                              top: 11,
                              right: 22,
                              child: ExpoLogo(light: true),
                            ),
                            Positioned(
                              left: 27,
                              right: 27,
                              bottom: 52,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 26,
                                        height: 1.5,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.gold
                                                  .withValues(alpha: 0.0),
                                              AppColors.gold,
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      const Text(
                                        'YOUR EXPO JOURNEY',
                                        style: TextStyle(
                                          color: AppColors.gold,
                                          fontSize: 10,
                                          letterSpacing: 2.2,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'Create your\naccount',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 35,
                                      height: 1.1,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Your journey to extraordinary experiences starts here.',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.80),
                                      fontSize: 12.5,
                                      height: 1.5,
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
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Get started',
                                      style: TextStyle(
                                        color: AppColors.ink,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.mint,
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.auto_awesome,
                                            size: 13,
                                            color: AppColors.dark,
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            'FREE ACCOUNT',
                                            style: TextStyle(
                                              color: AppColors.dark,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                const Text(
                                  'Fill in your details to create your visitor account.',
                                  style: TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),

                                const SizedBox(height: 26),

                                ExpoTextField(
                                  label: 'Full name',
                                  hint: 'Enter your full name',
                                  controller: _name,
                                  keyboard: TextInputType.name,
                                  validator: Validators.name,
                                ),

                                const SizedBox(height: 18),

                                ExpoTextField(
                                  label: 'Email address',
                                  hint: 'name@example.com',
                                  controller: _email,
                                  keyboard: TextInputType.emailAddress,
                                  validator: Validators.email,
                                ),

                                const SizedBox(height: 18),

                                ExpoTextField(
                                  label: 'Password',
                                  hint: 'Create a password',
                                  controller: _password,
                                  obscure: true,
                                  validator: Validators.password,
                                ),

                                const SizedBox(height: 12),

                                // مؤشر قوة كلمة المرور (عرض فقط)
                                _PasswordStrength(controller: _password),

                                const SizedBox(height: 14),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.mint
                                        .withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.lock_outline_rounded,
                                        size: 15,
                                        color: AppColors.green,
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Your account information is kept secure.',
                                          style: TextStyle(
                                            color: AppColors.muted,
                                            fontSize: 11.5,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 24),

                                PrimaryButton(
                                  label: 'Create account',
                                  onPressed: _submit,
                                  loading: _loading,
                                ),

                                const SizedBox(height: 24),

                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: AppColors.line,
                                        thickness: 1,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 13,
                                      ),
                                      child: Text(
                                        'ALREADY A VISITOR?',
                                        style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: AppColors.line,
                                        thickness: 1,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 18),

                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const LoginScreen(),
                                        ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.dark,
                                      backgroundColor: AppColors.mint
                                          .withValues(alpha: 0.25),
                                      side: const BorderSide(
                                        color: AppColors.dark,
                                        width: 1.2,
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
                                        Text(
                                          'Log in',
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 17,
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
                    padding: const EdgeInsets.only(top: 0, bottom: 28),
                    child: Transform.translate(
                      offset: const Offset(0, -6),
                      child: Center(
                        child: Text(
                          'EXPO 2030 RIYADH  •  CONNECTING WORLDS',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.muted.withValues(alpha: 0.8),
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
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

/// مؤشر قوة كلمة المرور - للعرض فقط ولا يؤثر على الـ validation
class _PasswordStrength extends StatelessWidget {
  final TextEditingController controller;

  const _PasswordStrength({required this.controller});

  int _score(String p) {
    if (p.isEmpty) return 0;
    int s = 0;
    if (p.length >= 6) s++;
    if (p.length >= 10) s++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) s++;
    if (RegExp(r'[0-9]').hasMatch(p) ||
        RegExp(r'[^A-Za-z0-9]').hasMatch(p)) {
      s++;
    }
    return s.clamp(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final score = _score(value.text);
        const labels = ['', 'Weak', 'Fair', 'Good', 'Strong'];
        final colors = [
          AppColors.line,
          const Color(0xFFE5484D),
          const Color(0xFFF2A93B),
          const Color(0xFF7BC47F),
          const Color(0xFF10A878),
        ];
        final active = colors[score];

        return AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: value.text.isEmpty ? 0.55 : 1,
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: List.generate(4, (i) {
                    final on = i < score;
                    return Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 4,
                        margin: EdgeInsets.only(right: i == 3 ? 0 : 5),
                        decoration: BoxDecoration(
                          color: on ? active : AppColors.line,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 46,
                child: Text(
                  labels[score],
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: active,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Decorative gold geometric artwork
class _GoldGeometry extends StatelessWidget {
  const _GoldGeometry();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _GoldGeometryPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _GoldGeometryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(size.width - 12, 90);

    for (int i = 0; i < 5; i++) {
      ringPaint.color =
          AppColors.gold.withValues(alpha: 0.26 - (i * 0.04));
      canvas.drawCircle(center, 35.0 + (i * 19), ringPaint);
    }

    final diamondPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final path = Path()
        ..moveTo(size.width - 75 + (i * 9), size.height - 60)
        ..lineTo(size.width - 20 + (i * 9), size.height - 115)
        ..lineTo(size.width + 35 + (i * 9), size.height - 60)
        ..lineTo(size.width - 20 + (i * 9), size.height - 5)
        ..close();

      canvas.drawPath(path, diamondPaint);
    }

    final dotPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.45);

    for (int i = 0; i < 5; i++) {
      for (int j = 0; j < 5; j++) {
        canvas.drawCircle(
          Offset(25 + (i * 13), 105 + (j * 13)),
          1.1,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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