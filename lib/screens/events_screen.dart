import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'event_details_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  static const _baseFilters = ['All', 'Today'];
  final _fs = FirestoreService();
  final _search = TextEditingController();
  String _filter = 'All';
  String _query = '';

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
    return SafeArea(
      child: StreamBuilder<List<ExpoEvent>>(
        stream: _fs.getEvents(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Could not load events'));
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data ?? [];
          final categories = all.map((e) => e.category).toSet().toList()..sort();
          final filters = [..._baseFilters, ...categories];
          final events = _applyFilter(all);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('RIYADH EXPO 2030',
                          style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w800,
                              color: AppColors.green)),
                      SizedBox(height: 4),
                      Text('Discover events',
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                    ],
                  ),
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
              const SizedBox(height: 14),
              TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search events and shows',
                  hintStyle: const TextStyle(color: AppColors.muted),
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.line)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: AppColors.green, width: 1.5)),
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final f in filters)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(f),
                          selected: _filter == f,
                          showCheckmark: false,
                          selectedColor: AppColors.dark,
                          backgroundColor: Colors.transparent,
                          labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color:
                                  _filter == f ? Colors.white : AppColors.ink),
                          shape: StadiumBorder(
                              side: BorderSide(
                                  color: _filter == f
                                      ? AppColors.dark
                                      : AppColors.line)),
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (all.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text('No events are available in the dataset.',
                        style: TextStyle(color: AppColors.muted)),
                  ),
                )
              else ...[
                if (events.isNotEmpty) _editorsPick(context, events.first),
                const SizedBox(height: 22),
                const Text('UPCOMING',
                    style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                        color: AppColors.green)),
                const SizedBox(height: 4),
                const Text('This week',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                const Divider(color: AppColors.line),
                if (events.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                        child: Text('No events match your search',
                            style: TextStyle(color: AppColors.muted))),
                  ),
                for (final e in events) _row(context, e),
              ],
            ],
          );
        },
      ),
    );
  }

  void _open(BuildContext context, ExpoEvent e) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => EventDetailsScreen(event: e)));

  Widget _editorsPick(BuildContext context, ExpoEvent e) => GestureDetector(
        onTap: () => _open(context, e),
        child: EventArt(
          height: 200,
          radius: 24,
          imageAsset: e.imageAsset,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      children: [
                        Text(e.day,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: AppColors.dark)),
                        Text(e.monthShort,
                            style: const TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green)),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  bottom: 0,
                  right: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("EDITOR'S PICK",
                          style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w800,
                              color: AppColors.mint)),
                      const SizedBox(height: 4),
                      Text(e.name,
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(e.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.9))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _row(BuildContext context, ExpoEvent e) => InkWell(
        onTap: () => _open(context, e),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line))),
          child: Row(
            children: [
              EventArt(width: 58, height: 58, radius: 11, imageAsset: e.imageAsset),
              const SizedBox(width: 10),
              SizedBox(
                width: 38,
                child: Column(
                  children: [
                    Text(e.day,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink)),
                    Text(e.monthShort,
                        style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: AppColors.green)),
                  ],
                ),
              ),
              Container(
                  width: 1,
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  color: AppColors.line),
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
                    const SizedBox(height: 3),
                    Text(e.name,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink)),
                    const SizedBox(height: 2),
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
}
