
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'welcome_screen.dart';
import 'interests_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;
  Future<List<String>>? _interestsFuture;

  static const Color ivory = Color(0xFFF5F0E6);
  static const Color gold = Color(0xFFC5A36B);
  static const Color teal = Color(0xFF71968B);
  static const Color terracotta = Color(0xFFBD795F);
  static const Color ink = Color(0xFF30312F);
  static const Color muted = Color(0xFF85847D);
  static const Color line = Color(0xFFE8E0D3);

  static const Map<String, String> _interestNames = {
    'technology': 'Technology',
    'planet': 'Planet',
    'humanity': 'Humanity',
    'culture': 'Culture',
    'collaboration': 'Collaboration',
  };

  @override
  void initState() {
    super.initState();
    _loadInterests();
  }

  void _loadInterests() {
    final user = FirebaseAuth.instance.currentUser;
    _interestsFuture = user == null
        ? Future.value([])
        : FirestoreService().getInterests(user.uid);
  }

  Future<void> _editInterests() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const InterestsScreen(isEditing: true),
      ),
    );

    if (changed == true && mounted) {
      setState(_loadInterests);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Visitor';
    final email = user?.email ?? '';

    return Scaffold(
      backgroundColor: ivory,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 38),
          children: [
            _header(),

            const SizedBox(height: 38),

            _pageHeading(),

            const SizedBox(height: 27),

            _profileIdentity(user, name, email),

            const SizedBox(height: 39),

            _sectionHeading(
              'Preferences',
              'MAKE YOUR EXPO EXPERIENCE YOURS',
            ),

            const SizedBox(height: 17),

            _preferences(),

            const SizedBox(height: 37),

            _sectionHeading(
              'Account',
              'YOUR ACCOUNT',
            ),

            const SizedBox(height: 16),

            _logoutTile(),

            const SizedBox(height: 38),

            _footer(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const BackCircle(),
        Image.asset(
          'assets/images/expo_2030_logo.png',
          height: 67,
          width: 58,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) {
            return const SizedBox(
              width: 58,
              height: 55,
              child: Center(
                child: Text(
                  'EXPO\n2030',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF236044),
                    fontSize: 15,
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(width: 42),
      ],
    );
  }

  Widget _pageHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 25,
              height: 2,
              color: gold,
            ),
            const SizedBox(width: 9),
            const Text(
              'YOUR EXPO JOURNEY',
              style: TextStyle(
                color: muted,
                fontSize: 9,
                letterSpacing: 2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'My Profile',
          style: TextStyle(
            color: ink,
            fontSize: 35,
            height: 1.1,
            letterSpacing: -1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Manage your details and personal preferences.',
          style: TextStyle(
            color: muted,
            fontSize: 12,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _profileIdentity(User? user, String name, String email) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFECE4D6),
        border: Border(
          left: BorderSide(color: gold, width: 3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ivory,
              border: Border.all(
                color: gold.withValues(alpha: 0.8),
                width: 1.3,
              ),
            ),
            child: Center(
              child: Text(
                initialsOf(user),
                style: const TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  email,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: teal,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'EXPO VISITOR',
                      style: TextStyle(
                        color: teal,
                        fontSize: 9,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title, String caption) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          caption,
          style: const TextStyle(
            color: muted,
            fontSize: 8,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }

  Widget _preferences() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: line),
          bottom: BorderSide(color: line),
        ),
      ),
      child: Column(
        children: [
          FutureBuilder<List<String>>(
            future: _interestsFuture,
            builder: (context, snapshot) {
              final interests = snapshot.data ?? [];

              final subtitle =
                  snapshot.connectionState == ConnectionState.waiting
                      ? 'Loading your interests...'
                      : interests.isEmpty
                          ? 'Choose what inspires you'
                          : interests
                              .map((id) => _interestNames[id] ?? id)
                              .join('  ·  ');

              return _settingRow(
                icon: Icons.auto_awesome_outlined,
                accent: gold,
                title: 'My Interests',
                subtitle: subtitle,
                onTap: _editInterests,
              );
            },
          ),

          _rowDivider(),

          _settingRow(
            icon: Icons.language_rounded,
            accent: teal,
            title: 'Language',
            subtitle: 'English',
            onTap: () {
              showMessage(
                context,
                'Language settings coming soon',
              );
            },
          ),

          _rowDivider(),

          _settingRow(
            icon: Icons.notifications_none_rounded,
            accent: terracotta,
            title: 'Notifications',
            subtitle: _notifications
                ? 'Event reminders are on'
                : 'Event reminders are off',
            trailing: Switch(
              value: _notifications,
              activeThumbColor: Colors.white,
              activeTrackColor: teal,
              inactiveTrackColor: line,
              onChanged: (value) {
                setState(() => _notifications = value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingRow({
    required IconData icon,
    required Color accent,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 19),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Icon(
                  icon,
                  size: 21,
                  color: accent,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: muted,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: line,
      indent: 47,
    );
  }

  Widget _logoutTile() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _logout,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 17),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: line),
              bottom: BorderSide(color: line),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.logout_rounded,
                size: 20,
                color: terracotta,
              ),
              SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Log out',
                  style: TextStyle(
                    color: Color(0xFF9C5546),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: muted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _footer() {
    return Column(
      children: [
        Container(
          width: 35,
          height: 1,
          color: gold,
        ),
        const SizedBox(height: 13),
        const Text(
          'EXPO 2030 RIYADH',
          style: TextStyle(
            color: muted,
            fontSize: 9,
            letterSpacing: 2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'A World of Experiences',
          style: TextStyle(
            color: muted,
            fontSize: 10,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }

  Future<void> _logout() async {
    await AuthService().logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const WelcomeScreen(),
      ),
      (route) => false,
    );
  }
}
