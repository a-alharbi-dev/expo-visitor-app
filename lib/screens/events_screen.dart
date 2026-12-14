import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/event.dart';
import '../services/firestore_service.dart';
import '../widgets/common.dart';
import '../widgets/expo_style.dart';
import 'event_details_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class EventsScreen extends StatefulWidget {
  final String initialQuery;

  const EventsScreen({
    super.key,
    this.initialQuery = '',
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  static const List<String> _baseFilters = ['All', 'Today'];

  final _fs = FirestoreService();
  final _search = TextEditingController();

  String _filter = 'All';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _search.text = widget.initialQuery;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<ExpoEvent> _applyFilter(List<ExpoEvent> all) {
    return all.where((e) {
      final okFilter = switch (_filter) {
        'All' => true,
        'Today' => e.isToday,
        _ => e.category == _filter,
      };

      final q = _query.trim().toLowerCase();

      final okQuery = q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q) ||
          e.location.toLowerCase().contains(q) ||
          e.tags.any((tag) => tag.toLowerCase().contains(q));

      return okFilter && okQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: ExpoStyle.bg,
      body: StreamBuilder<List<ExpoEvent>>(
        stream: _fs.getEvents(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const SafeArea(
              child: Center(
                child: Text('Could not load events'),
              ),
            );
          }

          if (snap.connectionState == ConnectionState.waiting) {
            return const SafeArea(
              child: Center(
                child: CircularProgressIndicator(
                  color: ExpoStyle.forest,
                ),
              ),
            );
          }

          final all = snap.data ?? [];

          final categories =
              all.map((e) => e.category).toSet().toList()..sort();

          final filters = [..._baseFilters, ...categories];
          final events = _applyFilter(all);

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                _header(context, user),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _searchBox(),
                      const SizedBox(height: 20),
                      _filterList(filters),
                      const SizedBox(height: 26),
                      if (all.isEmpty)
                        _emptyState()
                      else if (events.isNotEmpty) ...[
                        const ExpoSectionTitle(
                          eyebrow: 'THE EXPO COLLECTION',
                          title: 'Experiences worth discovering',
                        ),
                        const SizedBox(height: 16),
                        _featuredEvent(context, events.first),
                        const SizedBox(height: 32),
                        ExpoSectionTitle(
                          eyebrow: 'WHAT’S HAPPENING',
                          title: 'Explore experiences',
                          trailingText: '${events.length} EVENTS',
                        ),
                        const SizedBox(height: 16),
                        for (final event in events)
                          _eventCard(context, event),
                      ] else
                        _noResults(),
                      const SizedBox(height: 20),
                      _footer(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // HEADER

  Widget _header(BuildContext context, User? user) {
    final top = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(22, top + 18, 22, 32),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: ExpoStyle.headerGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(34),
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: ExpoRings()),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 1.5,
                          child: ColoredBox(color: ExpoStyle.goldLight),
                        ),
                        SizedBox(width: 9),
                        Text(
                          'EXPO 2030  /  RIYADH',
                          style: TextStyle(
                            color: ExpoStyle.goldLight,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Discover events',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 31,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                        fontFamily: 'Georgia',
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Find your next extraordinary experience.',
                      style: TextStyle(
                        color: Color(0xCCFFFFFF),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProfileScreen(),
                    ),
                  );
                },
                child: Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ExpoStyle.ivory,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ExpoStyle.goldLight,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    initialsOf(user),
                    style: const TextStyle(
                      color: ExpoStyle.deep,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SEARCH

  Widget _searchBox() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: ExpoStyle.cardDecoration(radius: 18),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: ExpoStyle.forest,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _search,
              onChanged: (value) {
                setState(() => _query = value);
              },
              style: const TextStyle(
                color: ExpoStyle.ink,
                fontSize: 13,
              ),
              decoration: const InputDecoration(
                hintText: 'Search events, themes, places...',
                hintStyle: TextStyle(
                  color: ExpoStyle.muted,
                  fontSize: 12.5,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _search.clear();
                setState(() => _query = '');
              },
              child: const Icon(
                Icons.close_rounded,
                color: ExpoStyle.muted,
                size: 19,
              ),
            ),
        ],
      ),
    );
  }

  // FILTERS

  Widget _filterList(List<String> filters) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final f = filters[index];
          final selected = _filter == f;

          return GestureDetector(
            onTap: () => setState(() => _filter = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: selected ? ExpoStyle.forest : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: selected ? ExpoStyle.forest : ExpoStyle.line,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: ExpoStyle.forest.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                f,
                style: TextStyle(
                  color: selected ? Colors.white : ExpoStyle.ink,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // FEATURED EVENT

  Widget _featuredEvent(BuildContext context, ExpoEvent event) {
    return GestureDetector(
      onTap: () => _open(context, event),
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
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: ExpoStyle.goldLight,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: ExpoStyle.deep,
                      size: 13,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'EDITOR’S SELECTION',
                      style: TextStyle(
                        color: ExpoStyle.deep,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                width: 50,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      event.day,
                      style: const TextStyle(
                        color: ExpoStyle.ink,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      event.monthShort.toUpperCase(),
                      style: const TextStyle(
                        color: ExpoStyle.emerald,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 19,
              right: 19,
              bottom: 19,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.category.toUpperCase(),
                    style: const TextStyle(
                      color: ExpoStyle.goldLight,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Georgia',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        color: ExpoStyle.goldLight,
                        size: 15,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          event.startTime,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_outward_rounded,
                        color: Colors.white,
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

  // EVENT CARDS

  Widget _eventCard(BuildContext context, ExpoEvent event) {
    return GestureDetector(
      onTap: () => _open(context, event),
      child: Container(
        height: 160,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(9),
        decoration: ExpoStyle.cardDecoration(radius: 20),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 119,
                height: double.infinity,
                child: EventArt(
                  imageAsset: ExpoStyle.imageFor(event),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.type.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ExpoStyle.emerald,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            color: ExpoStyle.mint,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_outward_rounded,
                            size: 14,
                            color: ExpoStyle.forest,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        event.name,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ExpoStyle.ink,
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Georgia',
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 11,
                          color: ExpoStyle.gold,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${event.day} ${event.monthShort}  ·  ${event.startTime}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ExpoStyle.muted,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: ExpoStyle.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ExpoStyle.muted,
                              fontSize: 9.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // EMPTY STATES

  Widget _emptyState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 65),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.auto_awesome_outlined,
              color: ExpoStyle.gold,
              size: 42,
            ),
            SizedBox(height: 15),
            Text(
              'Something wonderful is on its way',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ExpoStyle.ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                fontFamily: 'Georgia',
              ),
            ),
            SizedBox(height: 8),
            Text(
              'There are no events available right now.',
              style: TextStyle(
                color: ExpoStyle.muted,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noResults() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 55),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              color: ExpoStyle.gold,
              size: 38,
            ),
            SizedBox(height: 13),
            Text(
              'No matching experiences',
              style: TextStyle(
                color: ExpoStyle.ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 7),
            Text(
              'Try another search or choose a different theme.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ExpoStyle.muted,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footer() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 5),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 40,
              height: 1.5,
              color: ExpoStyle.gold,
            ),
            const SizedBox(height: 13),
            const Text(
              'FORESIGHT FOR TOMORROW',
              style: TextStyle(
                color: ExpoStyle.forest,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.5,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'EXPO 2030 RIYADH',
              style: TextStyle(
                color: ExpoStyle.muted,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, ExpoEvent event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailsScreen(event: event),
      ),
    );
  }
}