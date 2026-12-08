import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;

  static const Map<String, String> _interestNames = {
    'technology': 'Technology',
    'planet': 'Planet',
    'humanity': 'Humanity',
    'culture': 'Culture',
    'collaboration': 'Collaboration',
  };

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Visitor';
    final email = user?.email ?? '';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackCircle()),
            const SizedBox(height: 18),
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.dark,
                  child: Text(initialsOf(user),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                      Text(email,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _dayPass(name, user?.uid ?? ''),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  FutureBuilder<List<String>>(
                    future: user == null
                        ? Future.value([])
                        : FirestoreService().getInterests(user.uid),
                    builder: (context, s) => _tile(
                      Icons.auto_awesome_outlined,
                      'My Interests',
                      (s.data == null || s.data!.isEmpty)
                          ? 'None selected'
                          : s.data!.map((id) => _interestNames[id] ?? id).join(', '),
                      const Icon(Icons.chevron_right),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  _tile(Icons.translate, 'Language', 'English',
                      const Icon(Icons.chevron_right)),
                  const Divider(height: 1, color: AppColors.line),
                  _tile(
                    Icons.notifications_none,
                    'Notifications',
                    'Event reminders ${_notifications ? 'on' : 'off'}',
                    Switch(
                      value: _notifications,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.green,
                      onChanged: (v) => setState(() => _notifications = v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                await AuthService().logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (route) => false);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Log out',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8B2E2E))),
                    Icon(Icons.arrow_forward, size: 18, color: Color(0xFF8B2E2E)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(IconData icon, String title, String sub, Widget trailing) =>
      ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: AppColors.mint, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 20, color: AppColors.dark),
        ),
        title: Text(title,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.ink)),
        subtitle: Text(sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        trailing: trailing,
      );

  Widget _dayPass(String name, String uid) {
    final id = uid.length >= 8 ? uid.substring(0, 8).toUpperCase() : '00000000';
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            color: AppColors.dark,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DIGITAL DAY PASS',
                    style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                        color: AppColors.mint)),
                SizedBox(height: 14),
                Text('Riyadh Expo 2030',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                SizedBox(height: 4),
                Text('Visitor pass',
                    style: TextStyle(fontSize: 11, color: AppColors.mint)),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: AppColors.sand,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('VISITOR',
                          style:
                              TextStyle(fontSize: 8, color: AppColors.muted)),
                      Text(name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                      const SizedBox(height: 10),
                      Text('EXPO ID · $id',
                          style: const TextStyle(
                              fontSize: 9, color: AppColors.dark)),
                    ],
                  ),
                ),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(4),
                  child: const Icon(Icons.qr_code_2,
                      size: 64, color: AppColors.dark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
