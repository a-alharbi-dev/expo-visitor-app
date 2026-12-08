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
  if (parts.length >= 2) return (parts[0][0] + parts[1][0]).toUpperCase();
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
          final featured = events.where((e) => e.isFeatured).toList();
          final heroEvent = featured.isEmpty
              ? (events.isEmpty ? null : events.first)
              : featured.first;
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                height: 58,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF087A4D), Color(0xFF00563D)],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 30),
                    const Text('Expo 2030 Riyadh',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    IconButton(
                      onPressed: () => showMessage(
                          context, 'Notifications will be available soon'),
                      icon: const Icon(Icons.notifications_none,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
              Container(
                height: 82,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                color: const Color(0xFFF9FCF9),
                child: Stack(
                  children: [
                    Positioned(
                      right: 12,
                      top: 8,
                      child: Icon(Icons.spa_outlined,
                          size: 58, color: AppColors.green.withValues(alpha: .10)),
                    ),
                    Positioned(
                      right: 52,
                      bottom: -18,
                      child: Icon(Icons.eco_outlined,
                          size: 62, color: AppColors.green.withValues(alpha: .08)),
                    ),
                    const Align(
                        alignment: Alignment.centerLeft, child: ExpoLogo()),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _searchBox(),
                    const SizedBox(height: 18),
                    _categories(),
                    const SizedBox(height: 20),
                    if (snap.connectionState == ConnectionState.waiting)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (heroEvent != null)
                      _hero(context, heroEvent),
                    const SizedBox(height: 22),
                    _expoGallery(),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Made for you',
                            style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink)),
                        TextButton(
                          onPressed: onOpenEvents,
                          child: const Text('See all  →',
                              style: TextStyle(
                                  color: AppColors.green,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    if (user != null)
                      FutureBuilder<List<String>>(
                        future: fs.getInterests(user.uid),
                        builder: (context, state) {
                          final categories = (state.data ?? [])
                              .map((i) => interestToCategory[i])
                              .whereType<String>()
                              .toSet();
                          var picks = events
                              .where((e) => categories.contains(e.categoryId))
                              .toList();
                          if (picks.isEmpty) {
                            picks = events.where((e) => e.id == 'evt_007').toList();
                          }
                          if (picks.isEmpty) picks = events;
                          if (picks.isEmpty) return const SizedBox.shrink();
                          return _forYouCard(context, picks.first);
                        },
                      )
                    else if (events.any((e) => e.id == 'evt_007'))
                      _forYouCard(context,
                          events.firstWhere((e) => e.id == 'evt_007')),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _expoGallery() {
    const photos = [
      ('Expo at sunset', 'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/0c8eb7e97845466db08cbd5cc167275f?v=58209e9d'),
      ('A vision taking shape', 'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/86f0ad7c5ee549b7bbe78a50dc4745cb?v=4570f1f6'),
      ('The Expo masterplan', 'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/6d0f6877934a49779e85e8432588c702?v=a7d077cc'),
      ('A place to explore', 'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/7e8a41468d5040d9a389bd7e2840fa52?v=f69cec8b'),
      ('Welcome to Riyadh', 'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/a69429c6b976432cb89f249adbf8e04?v=59bd1ef2'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Explore Expo 2030',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.ink)),
        const SizedBox(height: 11),
        SizedBox(
          height: 142,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: photos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 11),
            itemBuilder: (context, index) => SizedBox(
              width: 224,
              child: EventArt(
                radius: 15,
                imageAsset: photos[index].$2,
                child: Container(
                  alignment: Alignment.bottomLeft,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: .68)],
                    ),
                  ),
                  child: Text(photos[index].$1,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchBox() => Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.line),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .05),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: AppColors.muted, size: 20),
            SizedBox(width: 10),
            Text('Search events, venues...',
                style: TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      );

  Widget _categories() {
    const items = [
      ('Technology', Icons.memory_rounded, Color(0xFFD8F0E6), Color(0xFF087A4D)),
      ('Planet', Icons.eco_rounded, Color(0xFFDDF2DD), Color(0xFF27945C)),
      ('Humanity', Icons.groups_rounded, Color(0xFFDCEEF7), Color(0xFF1684B6)),
      ('Culture', Icons.account_balance_rounded, Color(0xFFF8E6D1), Color(0xFFCB7B20)),
      ('Collaboration', Icons.handshake_rounded, Color(0xFFDCEFE4), Color(0xFF16744F)),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                    radius: 21,
                    backgroundColor: items[i].$3,
                    child: Icon(items[i].$2, color: items[i].$4, size: 21)),
                const SizedBox(height: 5),
                Text(items[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 9, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _hero(BuildContext context, ExpoEvent event) =>
      GestureDetector(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => EventDetailsScreen(event: event))),
        child: EventArt(
          height: 184,
          radius: 18,
          imageAsset: event.imageAsset,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFF031B31).withValues(alpha: .84),
                  Colors.transparent,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                      color: const Color(0xFF078D50),
                      borderRadius: BorderRadius.circular(7)),
                  child: const Text('Featured',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 8),
                Text(event.name,
                    maxLines: 2,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(event.shortDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 10, height: 1.25)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_month,
                        color: Colors.white, size: 13),
                    const SizedBox(width: 5),
                    Text(event.day + ' ' + event.monthTitle + ' · ' + event.startTime,
                        style: const TextStyle(color: Colors.white, fontSize: 10)),
                    const Spacer(),
                    const CircleAvatar(
                        radius: 13,
                        backgroundColor: Color(0xFF0B9B5A),
                        child: Icon(Icons.arrow_forward,
                            color: Colors.white, size: 15)),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  Widget _forYouCard(BuildContext context, ExpoEvent event) => GestureDetector(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => EventDetailsScreen(event: event))),
        child: EventArt(
          height: 142,
          radius: 15,
          imageAsset: event.imageAsset,
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  const Color(0xFF17251D).withValues(alpha: .86),
                  Colors.transparent,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: const Color(0xFF078D50),
                      borderRadius: BorderRadius.circular(6)),
                  child: const Text('Recommended',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 5),
                Text(event.name,
                    maxLines: 2,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(event.day + ' ' + event.monthTitle + ' · ' + event.startTime,
                    style: const TextStyle(color: Colors.white, fontSize: 10)),
              ],
            ),
          ),
        ),
      );
}
