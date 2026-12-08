import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://www.expo2030riyadh.sa/_next/image?q=75&url=https%3A%2F%2Frex-p-001.sitecorecontenthub.cloud%2Fapi%2Fpublic%2Fcontent%2Fa69429c6b976432cb89f249adbf8e04%3Fv%3D59bd1ef2&w=3840',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: const Color(0xFF064E3B)),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: .05),
                  Colors.transparent,
                  const Color(0xFF032F2E).withValues(alpha: .30),
                  const Color(0xFF032F2E).withValues(alpha: .92),
                ],
                stops: const [0, .38, .68, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 34, 28, 28),
              child: Column(
                children: [
                  const SizedBox(height: 28),
                  Image.network(
                    'https://ised-isde.canada.ca/cipo/trademark-search/media/2445035.png',
                    width: 190,
                    height: 90,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Text(
                      'EXPO 2030 RIYADH',
                      style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox.shrink(),
                  const Spacer(),
                  const Text('Welcome to\nExpo 2030 Riyadh',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 29,
                        height: 1.08,
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 10),
                  const Text('Foresight for Tomorrow',
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 22),
                  const Text('Discover • Explore • Be Inspired',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: 190,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen())),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF078D50),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Get Started',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          SizedBox(width: 12),
                          Icon(Icons.arrow_forward, size: 18),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: const Text('I already have an account',
                        style: TextStyle(color: Colors.white, fontSize: 13)),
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
