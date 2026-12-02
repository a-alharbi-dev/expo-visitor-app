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

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;

  @override
  void dispose() {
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
          (route) => false);
    } catch (e) {
      if (mounted) showMessage(context, AuthService.messageFor(e));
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
      if (mounted) showMessage(context, 'Password reset email sent');
    } catch (e) {
      if (mounted) showMessage(context, AuthService.messageFor(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [BackCircle(), ExpoLogo()],
                ),
                const SizedBox(height: 28),
                const Text('WELCOME BACK',
                    style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                        color: AppColors.green)),
                const SizedBox(height: 10),
                const Text('Log in to explore',
                    style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                const SizedBox(height: 8),
                const Text('Your personal plan for Expo 2030 is waiting.',
                    style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 24),
                ExpoTextField(
                    label: 'Email address',
                    hint: 'you@example.com',
                    controller: _email,
                    keyboard: TextInputType.emailAddress,
                    validator: Validators.email),
                const SizedBox(height: 16),
                ExpoTextField(
                    label: 'Password',
                    hint: 'Your password',
                    controller: _password,
                    obscure: true,
                    validator: Validators.password),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _forgot,
                    child: const Text('Forgot password?',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.green)),
                  ),
                ),
                const SizedBox(height: 6),
                PrimaryButton(
                    label: 'Log in', loading: _loading, onPressed: _submit),
                const SizedBox(height: 18),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('New to Expo? ',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 13)),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen())),
                        child: const Text('Create account',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: AppColors.dark)),
                      ),
                    ],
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
