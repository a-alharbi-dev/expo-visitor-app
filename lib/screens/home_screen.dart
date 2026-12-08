import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'event_details_screen.dart';
import 'profile_screen.dart';

String initialsOf(User? u) {
  final n = (u?.displayName ?? u?.email ?? 'V').trim();
  final parts = n.split(RegExp(r'\s+'));
  if (parts.length >= 2) {
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
  return n.substring(0, n.length >= 2 ? 2 : 1).toUpperCase();
}

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenEvents;
  const HomeScreen({super.key, required this.onOpenEvents});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    final user = FirebaseAuth.instance.currentUser;
    return SafeArea(
      child: StreamBuilder<List<ExpoEvent>>(
        stream: fs.getEvents(),
        builder: (context, snap) {
          final events = snap.data ?? [];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const ExpoLogo(),
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProfileScreen())),
                    child: CircleAvatar(
                      radius: 19,
                      backgroundColor: AppColors.mint,
                      child: Text(initialsOf(user),
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.dark)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _searchBox('Search the Expo'),
              const SizedBox(height: 18),
              _hero(onOpenEvents),
              const SizedBox(height: 26),
              _sectionTitle('Explore', 'View all', null),
              const SizedBox(height: 12),
              Row(
                children: const [
                  _Shortcut('Pavilions', Icons.explore_outlined, AppColors.mint),
                  SizedBox(width: 8),
                  _Shortcut('Dining', Icons.restaurant, AppColors.sand),
                  SizedBox(width: 8),
                  _Shortcut('Transport', Icons.train_outlined, AppColors.mint),
                  SizedBox(width: 8),
                  _Shortcut('Shows', Icons.movie_outlined, AppColors.sand),
                ],
              ),
              const SizedBox(height: 26),
              _sectionTitle('Featured events', 'All events', onOpenEvents),
              const SizedBox(height: 8),
              if (snap.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (events.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('No events are available in the dataset.',
                      style: TextStyle(color: AppColors.muted)),
                )
              else
                for (final e in events.where((event) => event.isFeatured).take(3))
                  _featuredRow(context, e),
              const SizedBox(height: 22),
              _sectionTitle('Made for you', 'Refresh', null),
              const SizedBox(height: 12),
              if (user != null)
                FutureBuilder<List<String>>(
                  future: fs.getInterests(user.uid),
                  builder: (context, s) {
                    final cats = (s.data ?? [])
                        .map((i) => interestToCategory[i])
                        .whereType<String>()
                        .toSet();
                    var picks =
                        events.where((e) => cats.contains(e.categoryId)).toList();
                    if (picks.isEmpty) picks = events;
                    return Column(
                      children: [
                        for (final e in picks.take(2)) _forYouCard(context, e),
                      ],
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _searchBox(String hint) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(children: [
          const Icon(Icons.search, size: 20, color: AppColors.muted),
          const SizedBox(width: 10),
          Text(hint, style: const TextStyle(color: AppColors.muted)),
        ]),
      );

  Widget _hero(VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: EventArt(
          height: 210,
          radius: 24,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text("WHAT'S NEW",
                      style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 1)),
                ),
                const SizedBox(height: 8),
                const Text('The future has a new home',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                    "Discover the first look at Riyadh's extraordinary Expo district.",
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12)),
                const SizedBox(height: 8),
                const Text('Explore the story  →',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      );

  Widget _sectionTitle(String t, String action, VoidCallback? onTap) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(t,
              style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink)),
          GestureDetector(
            onTap: onTap,
            child: Text('$action  →',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.green)),
          ),
        ],
      );

  Widget _featuredRow(BuildContext context, ExpoEvent e) => InkWell(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => EventDetailsScreen(event: e))),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              EventArt(
                width: 78,
                height: 78,
                radius: 14,
                imageAsset: e.imageAsset,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: _dateBadge(e),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.type.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                            color: AppColors.green)),
                    const SizedBox(height: 4),
                    Text(e.name,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink)),
                    const SizedBox(height: 3),
                    Text('${e.startTime} · ${e.location}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.muted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.ink),
            ],
          ),
        ),
      );

  Widget _dateBadge(ExpoEvent e) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text('${e.day} ${e.monthShort}',
            style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: AppColors.dark)),
      );

  Widget _forYouCard(BuildContext context, ExpoEvent e) => GestureDetector(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => EventDetailsScreen(event: e))),
        child: EventArt(
          height: 148,
          radius: 18,
          imageAsset: e.imageAsset,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  AppColors.dark.withValues(alpha: 0.88),
                  AppColors.dark.withValues(alpha: 0.08),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(e.category.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: AppColors.mint)),
                const SizedBox(height: 6),
                Text(e.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                const SizedBox(height: 4),
                Text('${e.day} ${e.monthTitle} · ${e.timeRange} · ${e.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.9))),
              ],
            ),
          ),
        ),
      );
}

class _Shortcut extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _Shortcut(this.label, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () => showMessage(context, '$label coming in a later sprint'),
        child: Container(
          height: 84,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                  radius: 17,
                  backgroundColor: Colors.white,
                  child: Icon(icon, size: 18, color: AppColors.dark)),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink)),
            ],
          ),
        ),
      ),
    );
  }
}
