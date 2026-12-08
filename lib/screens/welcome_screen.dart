import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
          SvgPicture.asset('assets/images/welcome-expo-scene.svg',
              fit: BoxFit.cover),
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
                  SvgPicture.asset('assets/images/expo-mark-green.svg',
                      width: 104, height: 104),
                  const SizedBox(height: 8),
                  const Text('EXPO 2030\\nRIYADH',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        height: 1.02,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .4,
                      )),
                  const Spacer(),
                  const Text('Welcome to\\nExpo 2030 Riyadh',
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
