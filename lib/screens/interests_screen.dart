
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class InterestsScreen extends StatefulWidget {
  final bool isEditing;

  const InterestsScreen({
    super.key,
    this.isEditing = false,
  });

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  static const Color ivory = Color(0xFFF5F0E6);
  static const Color gold = Color(0xFFC5A36B);
  static const Color teal = Color(0xFF71968B);
  static const Color terracotta = Color(0xFFBD795F);
  static const Color ink = Color(0xFF30312F);
  static const Color muted = Color(0xFF85847D);
  static const Color line = Color(0xFFE8E0D3);

  static const List<Map<String, String>> _all = [
    {'id': 'technology', 'name': 'Technology'},
    {'id': 'planet', 'name': 'Planet'},
    {'id': 'humanity', 'name': 'Humanity'},
    {'id': 'culture', 'name': 'Culture'},
    {'id': 'collaboration', 'name': 'Collaboration'},
  ];

  final Set<String> _selected = {};
  final FirestoreService _fs = FirestoreService();

  bool _loading = false;
  bool _initialLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedInterests();
  }

  Future<void> _loadSavedInterests() async {
    if (widget.isEditing) {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        try {
          final saved = await _fs.getInterests(user.uid);
          _selected.addAll(saved);
        } catch (_) {
          if (mounted) {
            showMessage(context, 'Could not load saved interests');
          }
        }
      }
    }

    if (mounted) {
      setState(() => _initialLoading = false);
    }
  }

  Future<void> _save() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMessage(context, 'Please sign in again');
      return;
    }

    if (_selected.isEmpty) {
      showMessage(context, 'Please select at least one interest');
      return;
    }

    setState(() => _loading = true);

    try {
      // Keeps the existing Firestore users/{uid} document
      // and updates only its interests field.
      await _fs.saveInterests(user.uid, _selected.toList());

      if (!mounted) return;

      if (widget.isEditing) {
        Navigator.pop(context, true);
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeShell(),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Could not save interests. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.isEditing;

    return Scaffold(
      backgroundColor: ivory,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _initialLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: gold),
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const BackCircle(),
                              const ExpoLogo(),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _hero(editing),
                          const SizedBox(height: 28),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Choose your interests',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: ink,
                                ),
                              ),
                              _counter(),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Your choices help us personalize your Expo journey.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: muted,
                            ),
                          ),
                          const SizedBox(height: 20),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 4,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 150,
                            ),
                            itemBuilder: (context, index) {
                              final item = _all[index];
                              return _interestCard(item, index);
                            },
                          ),
                          const SizedBox(height: 12),
                          _interestCard(_all[4], 4, wide: true),
                          const SizedBox(height: 22),
                          Center(
                            child: Text(
                              '${_selected.length} interests selected',
                              style: const TextStyle(
                                fontSize: 11,
                                color: muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
              decoration: const BoxDecoration(
                color: ivory,
                border: Border(top: BorderSide(color: line)),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _loading || _initialLoading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ink,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _loading
                          ? const SizedBox(
                              height: 21,
                              width: 21,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  editing ? 'Save Changes' : 'Save and continue',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 11),
                  const Text(
                    'PERSONALIZE YOUR EXPO 2030 EXPERIENCE',
                    style: TextStyle(
                      color: muted,
                      fontSize: 9,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero(bool editing) {
    return Container(
      height: 205,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFE9DFCE),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -55,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: gold.withValues(alpha: 0.65),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 32,
            bottom: -75,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: teal.withValues(alpha: 0.25),
                  width: 24,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(23),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 25, height: 2, color: gold),
                    const SizedBox(width: 9),
                    const Text(
                      'EXPO 2030 RIYADH',
                      style: TextStyle(
                        color: ink,
                        fontSize: 10,
                        letterSpacing: 1.8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  editing ? 'Refine your journey.' : 'What inspires you?',
                  style: const TextStyle(
                    color: ink,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 9),
                SizedBox(
                  width: 260,
                  child: Text(
                    editing
                        ? 'Update your interests to shape a more personal experience.'
                        : 'Explore new ideas, discover inspiring experiences, and make your visit yours.',
                    style: const TextStyle(
                      color: Color(0xFF66645D),
                      fontSize: 11,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _counter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFE9DFCE),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        '${_selected.length} / 5',
        style: const TextStyle(
          color: ink,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _interestCard(
    Map<String, String> item,
    int index, {
    bool wide = false,
  }) {
    final id = item['id']!;
    final selected = _selected.contains(id);

    const accents = [gold, teal, terracotta, ink, teal];

    final icons = [
      Icons.memory_rounded,
      Icons.public_rounded,
      Icons.diversity_3_rounded,
      Icons.museum_rounded,
      Icons.handshake_rounded,
    ];

    const descriptions = [
      'Innovation & future',
      'Nature & sustainability',
      'People & communities',
      'Arts & heritage',
      'Ideas & connections',
    ];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFEDE3D2) : Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: selected ? gold : line,
          width: selected ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => _toggle(id),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 18 : 13,
            vertical: 12,
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: accents[index].withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icons[index],
                  color: accents[index],
                  size: 23,
                ),
              ),
              SizedBox(width: wide ? 15 : 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name']!,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      descriptions[index],
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                color: selected ? gold : line,
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
