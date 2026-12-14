import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/event.dart';
import '../services/firestore_service.dart';
import '../widgets/common.dart';
import '../widgets/expo_style.dart';
import 'event_details_screen.dart';
import 'profile_screen.dart';

String initialsOf(User? user) {
  final name = (user?.displayName ?? user?.email ?? 'V').trim();
  if (name.isEmpty) return 'V';

  final parts = name.split(RegExp(r'\s+'));
  if (parts.length > 1) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
}

class HomeScreen extends StatelessWidget {
  final ValueChanged<String> onOpenEvents;

  const HomeScreen({
    super.key,
    required this.onOpenEvents,
  });

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();
    final user = FirebaseAuth.instance.currentUser;

    final displayName = (user?.displayName ?? '').trim();
    final firstName =
        displayName.isEmpty ? '' : displayName.split(RegExp(r'\s+')).first;

    return Container(
      color: ExpoStyle.bg,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: StreamBuilder<List<ExpoEvent>>(
          stream: fs.getEvents(),
          builder: (context, snapshot) {
            final events = snapshot.data ?? [];

            final featured = events.where((e) => e.isFeatured).toList();
            final heroEvent = featured.isNotEmpty
                ? featured.first
                : (events.isNotEmpty ? events.first : null);

            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                _buildHeroHeader(context, user, firstName),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 34),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExpoSectionTitle(
                        title: 'Explore by theme',
                        subtitle: 'Discover what inspires you',
                        action: 'VIEW ALL',
                        onAction: () => onOpenEvents(''),
                      ),
                      const SizedBox(height: 20),
                      _categories(),
                      const SizedBox(height: 38),
                      ExpoSectionTitle(
                        eyebrow: 'FEATURED',
                        title: 'Featured experience',
                        subtitle: 'Something extraordinary awaits',
                        action: 'VIEW ALL',
                        onAction: () => onOpenEvents(''),
                      ),
                      const SizedBox(height: 18),
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          events.isEmpty)
                        _loadingCard()
                      else if (heroEvent != null)
                        _featuredEvent(context, heroEvent)
                      else
                        _emptyEvents(),
                      const SizedBox(height: 40),
                      ExpoSectionTitle(
                        eyebrow: 'PERSONALIZED',
                        title: 'Made for you',
                        subtitle: 'Experiences inspired by your interests',
                        action: 'SEE ALL',
                        onAction: () => onOpenEvents(''),
                      ),
                      const SizedBox(height: 18),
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
                              picks = events
                                  .where((e) => e.id == 'evt_007')
                                  .toList();
                            }

                            if (picks.isEmpty) picks = events;

                            if (picks.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            return _forYouCard(context, picks.first);
                          },
                        )
                      else if (events.any((e) => e.id == 'evt_007'))
                        _forYouCard(
                          context,
                          events.firstWhere((e) => e.id == 'evt_007'),
                        ),
                      const SizedBox(height: 42),
                      _expoGallery(),
                      const SizedBox(height: 10),
                      _closingSignature(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // HERO HEADER

  Widget _buildHeroHeader(
    BuildContext context,
    User? user,
    String firstName,
  ) {
    final top = MediaQuery.of(context).padding.top;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(34),
      ),
      child: SizedBox(
        height: 510 + top,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              ExpoStyle.heroImage,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: ExpoStyle.headerGradient,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.30, 0.62, 1.0],
                  colors: [
                    ExpoStyle.night.withValues(alpha: 0.80),
                    ExpoStyle.deep.withValues(alpha: 0.25),
                    ExpoStyle.deep.withValues(alpha: 0.70),
                    ExpoStyle.deep.withValues(alpha: 0.96),
                  ],
                ),
              ),
            ),
            const Positioned.fill(child: ExpoRings()),
            Padding(
              padding: EdgeInsets.fromLTRB(22, top + 14, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const ExpoLogo(),
                      const Spacer(),
                      _roundHeaderButton(
                        Icons.notifications_none_rounded,
                        onTap: () => showMessage(
                          context,
                          'Notifications will be available soon',
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          width: 43,
                          height: 43,
                          decoration: BoxDecoration(
                            color: ExpoStyle.ivory,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: ExpoStyle.goldLight,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initialsOf(user),
                            style: const TextStyle(
                              color: ExpoStyle.deep,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    firstName.isEmpty
                        ? 'WELCOME, EXPLORER'
                        : 'WELCOME, ${firstName.toUpperCase()}',
                    style: const TextStyle(
                      color: ExpoStyle.goldLight,
                      fontSize: 11,
                      letterSpacing: 2.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'Your world\nof possibilities.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 39,
                      height: 1.08,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1.3,
                      fontFamily: 'Georgia',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: 105,
                    height: 2,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [ExpoStyle.goldLight, Color(0x00E7C98E)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: ExpoStyle.goldLight,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'RIYADH  ·  SAUDI ARABIA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _searchBox(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundHeaderButton(
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: CircleBorder(
        side: BorderSide(
          color: Colors.white.withValues(alpha: 0.40),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(icon, color: Colors.white, size: 21),
        ),
      ),
    );
  }

  // SEARCH

  Widget _searchBox() {
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: ExpoStyle.goldLight.withValues(alpha: 0.8),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search_rounded,
              color: ExpoStyle.forest,
              size: 23,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                textInputAction: TextInputAction.search,
                onSubmitted: onOpenEvents,
                style: const TextStyle(
                  color: ExpoStyle.ink,
                  fontSize: 13,
                ),
                decoration: const InputDecoration(
                  hintText: 'Search events, venues...',
                  hintStyle: TextStyle(
                    color: ExpoStyle.muted,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => onOpenEvents(''),
              child: const Icon(
                Icons.tune_rounded,
                color: ExpoStyle.gold,
                size: 21,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // THEMES

  Widget _categories() {
    const items = [
      (
        'Technology',
        'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/0c8eb7e97845466db08cbd5cc167275f?v=58209e9d',
        Icons.memory_rounded,
      ),
      (
        'Planet',
        'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/86f0ad7c5ee549b7bbe78a50dc4745cb?v=4570f1f6',
        Icons.public_rounded,
      ),
      (
        'Humanity',
        'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/6d0f6877934a49779e85e8432588c702?v=a7d077cc',
        Icons.diversity_3_rounded,
      ),
      (
        'Culture',
        'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/7e8a41468d5040d9a389bd7e2840fa52?v=f69cec8b',
        Icons.museum_rounded,
      ),
      (
        'Collaboration',
        'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/a69429c6b976432cb89f249adbf8e04?v=59bd1ef2',
        Icons.handshake_rounded,
      ),
    ];

    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final item = items[index];

          return SizedBox(
            width: 88,
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: ExpoStyle.gold.withValues(alpha: 0.85),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: ExpoStyle.deep.withValues(alpha: 0.10),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          item.$2,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: ExpoStyle.mint,
                            child: Icon(
                              item.$3,
                              color: ExpoStyle.forest,
                              size: 29,
                            ),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                ExpoStyle.deep.withValues(alpha: 0.30),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                Text(
                  item.$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ExpoStyle.ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // FEATURED EXPERIENCE

  Widget _featuredEvent(BuildContext context, ExpoEvent event) {
    return GestureDetector(
      onTap: () => _openEvent(context, event),
      child: Container(
        height: 320,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: ExpoStyle.deep,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: ExpoStyle.deep.withValues(alpha: 0.20),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            EventArt(
              imageAsset: ExpoStyle.imageFor(event),
              radius: 26,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.03),
                    Colors.transparent,
                    ExpoStyle.deep.withValues(alpha: 0.95),
                  ],
                  stops: const [0, 0.35, 1],
                ),
              ),
            ),
            Positioned(
              top: 18,
              left: 18,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: ExpoStyle.goldLight,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'FEATURED',
                  style: TextStyle(
                    color: ExpoStyle.deep,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 19,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      height: 1.12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Georgia',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.shortDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: ExpoStyle.goldLight,
                        size: 15,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${event.day} ${event.monthTitle}  ·  ${event.startTime}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: ExpoStyle.goldLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: ExpoStyle.deep,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PERSONAL RECOMMENDATION

  Widget _forYouCard(BuildContext context, ExpoEvent event) {
    return GestureDetector(
      onTap: () => _openEvent(context, event),
      child: Container(
        height: 190,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: ExpoStyle.deep,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: ExpoStyle.deep.withValues(alpha: 0.16),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            EventArt(
              imageAsset: ExpoStyle.imageFor(event),
              radius: 24,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    ExpoStyle.deep.withValues(alpha: 0.95),
                    ExpoStyle.deep.withValues(alpha: 0.70),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.52, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: ExpoStyle.goldLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'PICKED FOR YOU',
                      style: TextStyle(
                        color: ExpoStyle.deep,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                  const SizedBox(height: 11),
                  Text(
                    event.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Georgia',
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: ExpoStyle.goldLight,
                        size: 13,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          '${event.day} ${event.monthTitle} · ${event.startTime}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: ExpoStyle.goldLight,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // EXPO GALLERY

  Widget _expoGallery() {
    final photos = [
      (
        'The Expo masterplan',
        ExpoStyle.masterplanImage,
        'Aerial view of the Expo site',
      ),
      (
        'A vision taking shape',
        'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/86f0ad7c5ee549b7bbe78a50dc4745cb?v=4570f1f6',
        'A vision for tomorrow',
      ),
      (
        'Technology for tomorrow',
        'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/0c8eb7e97845466db08cbd5cc167275f?v=58209e9d',
        'Innovation and technology',
      ),
      (
        'Culture and connection',
        'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/7e8a41468d5040d9a389bd7e2840fa52?v=f69cec8b',
        'Culture and creativity',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExpoSectionTitle(
          eyebrow: 'GALLERY',
          title: 'Discover Expo 2030',
          subtitle: 'A glimpse into a world of possibilities',
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 245,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: photos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final photo = photos[index];

              return Container(
                width: 275,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: ExpoStyle.deep.withValues(alpha: 0.14),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        photo.$2,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: ExpoStyle.mint,
                          child: const Icon(
                            Icons.image_outlined,
                            color: ExpoStyle.forest,
                            size: 35,
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              ExpoStyle.deep.withValues(alpha: 0.88),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 17,
                        right: 17,
                        bottom: 17,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              photo.$3.toUpperCase(),
                              style: const TextStyle(
                                color: ExpoStyle.goldLight,
                                fontSize: 8,
                                letterSpacing: 1.3,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    photo.$1,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Georgia',
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_outward_rounded,
                                  color: ExpoStyle.goldLight,
                                  size: 20,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // FOOTER SIGNATURE

  Widget _closingSignature() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 40,
              height: 1.5,
              color: ExpoStyle.gold,
            ),
            const SizedBox(height: 14),
            const Text(
              'FORESIGHT FOR TOMORROW',
              style: TextStyle(
                color: ExpoStyle.forest,
                fontSize: 9,
                letterSpacing: 2.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'EXPO 2030 RIYADH',
              style: TextStyle(
                color: ExpoStyle.muted,
                fontSize: 9,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // LOADING / EMPTY STATES

  Widget _loadingCard() {
    return Container(
      height: 260,
      decoration: ExpoStyle.cardDecoration(radius: 25),
      child: const Center(
        child: CircularProgressIndicator(color: ExpoStyle.forest),
      ),
    );
  }

  Widget _emptyEvents() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: ExpoStyle.cardDecoration(radius: 22),
      child: const Column(
        children: [
          Icon(
            Icons.auto_awesome_outlined,
            color: ExpoStyle.gold,
            size: 35,
          ),
          SizedBox(height: 12),
          Text(
            'New experiences are on their way',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ExpoStyle.ink,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _openEvent(BuildContext context, ExpoEvent event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailsScreen(event: event),
      ),
    );
  }
}