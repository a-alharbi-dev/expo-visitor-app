import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B5A33), Color(0xFF064E2B)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                const Center(child: ExpoLogo(light: true)),
                const Spacer(),
                const Text('FORESIGHT FOR TOMORROW',
                    style: TextStyle(
                        color: AppColors.mint,
                        fontSize: 11,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                const Text('Welcome to\nExpo',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 44,
                        height: 1.05,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Text(
                    'Your personal guide to new ideas, cultures, and experiences in Riyadh.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 15,
                        height: 1.4)),
                const SizedBox(height: 18),
                Row(children: [
                  Container(width: 22, height: 3, color: AppColors.green),
                  const SizedBox(width: 6),
                  Container(width: 22, height: 3, color: AppColors.sand),
                ]),
                const SizedBox(height: 48),
                PrimaryButton(
                  label: 'Create account',
                  light: true,
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen())),
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: const Text('I already have an account  →',
                        style: TextStyle(color: Colors.white, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
