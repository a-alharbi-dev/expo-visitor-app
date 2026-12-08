import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  static const _all = [
    {'id': 'technology', 'name': 'Technology'},
    {'id': 'planet', 'name': 'Planet'},
    {'id': 'humanity', 'name': 'Humanity'},
    {'id': 'culture', 'name': 'Culture'},
    {'id': 'collaboration', 'name': 'Collaboration'},
  ];
  final Set<String> _selected = {};
  final _fs = FirestoreService();
  bool _loading = false;

  Future<void> _save() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _loading = true);
    try {
      await _fs.saveInterests(user.uid, _selected.toList());
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeShell()),
          (route) => false);
    } catch (e) {
      if (mounted) showMessage(context, 'Could not save interests');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [BackCircle(), ExpoLogo()],
              ),
              const SizedBox(height: 28),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Text('STEP 2 OF 2',
                    style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark)),
              ),
              const SizedBox(height: 14),
              const Text('What inspires you?',
                  style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink)),
              const SizedBox(height: 8),
              const Text(
                  'Select a few interests and we\'ll shape recommendations around you.',
                  style: TextStyle(color: AppColors.muted, height: 1.4)),
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < _all.length; i++) _chip(i, _all[i]['id']!, _all[i]['name']!),
                ],
              ),
              const SizedBox(height: 30),
              Center(
                child: Text('${_selected.length} interests selected',
                    style:
                        const TextStyle(color: AppColors.muted, fontSize: 12)),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                  label: 'Save and continue',
                  loading: _loading,
                  onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(int i, String id, String label) {
    final on = _selected.contains(id);
    return GestureDetector(
      onTap: () => setState(() {
        on ? _selected.remove(id) : _selected.add(id);
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: on ? AppColors.dark : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: on ? AppColors.dark : AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('0${i + 1}',
                style: TextStyle(
                    fontSize: 9,
                    color: on ? AppColors.mint : AppColors.muted)),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                    color: on ? Colors.white : AppColors.ink)),
            if (on) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check, size: 14, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }
}
