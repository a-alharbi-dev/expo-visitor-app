import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/expo_style.dart';
import 'events_screen.dart';
import 'home_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  String _searchQuery = '';

  final List<IconData> _icons = const [
    Icons.home_outlined,
    Icons.calendar_today_outlined,
    Icons.auto_awesome_outlined,
    Icons.map_outlined,
  ];

  final List<String> _labels = const [
    'Home',
    'Event',
    'Plan',
    'Map',
  ];

  void _selectPage(int index) {
    setState(() => _index = index);
  }

  void _openEventsWithSearch(String query) {
    setState(() {
      _searchQuery = query;
      _index = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExpoStyle.bg,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onOpenEvents: _openEventsWithSearch,
          ),
          EventsScreen(
            key: ValueKey(_searchQuery),
            initialQuery: _searchQuery,
          ),
          const _ComingSoon(
            title: 'Your Smart Visit Plan',
            subtitle: 'Your personalized Expo journey is coming soon.',
            icon: Icons.auto_awesome_rounded,
            image: ExpoStyle.heroImage,
          ),
          const _ComingSoon(
            title: 'Explore Expo',
            subtitle: 'Discover the world through our interactive map.',
            icon: Icons.map_outlined,
            image: ExpoStyle.masterplanImage,
          ),
        ],
      ),
      bottomNavigationBar: _ExpoNavigationBar(
        selectedIndex: _index,
        onSelected: _selectPage,
        icons: _icons,
        labels: _labels,
      ),
    );
  }
}

class _ExpoNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<IconData> icons;
  final List<String> labels;

  const _ExpoNavigationBar({
    required this.selectedIndex,
    required this.onSelected,
    required this.icons,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: ExpoStyle.line, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: ExpoStyle.deep.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Row(
            children: List.generate(
              icons.length,
              (index) {
                final selected = selectedIndex == index;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => onSelected(index),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color:
                            selected ? ExpoStyle.forest : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: ExpoStyle.forest
                                      .withValues(alpha: 0.25),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            transitionBuilder: (child, animation) {
                              return ScaleTransition(
                                scale: animation,
                                child: FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              );
                            },
                            child: Icon(
                              icons[index],
                              key: ValueKey(selected),
                              color: selected
                                  ? ExpoStyle.goldLight
                                  : ExpoStyle.muted,
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 5),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 250),
                            style: TextStyle(
                              color:
                                  selected ? Colors.white : ExpoStyle.muted,
                              fontSize: 10,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                            child: Text(labels[index]),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String image;

  const _ComingSoon({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExpoStyle.bg,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(34),
              ),
              child: SizedBox(
                height: 320,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      image,
                      fit: BoxFit.cover,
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
                          colors: [
                            ExpoStyle.night.withValues(alpha: 0.55),
                            ExpoStyle.deep.withValues(alpha: 0.45),
                            ExpoStyle.deep.withValues(alpha: 0.85),
                          ],
                        ),
                      ),
                    ),
                    const Positioned.fill(child: ExpoRings()),
                    Center(
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.14),
                          border: Border.all(
                            color: ExpoStyle.goldLight.withValues(alpha: 0.8),
                            width: 1.2,
                          ),
                        ),
                        child: Icon(
                          icon,
                          color: ExpoStyle.goldLight,
                          size: 40,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: ExpoStyle.ink,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Georgia',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: ExpoStyle.muted,
                          fontSize: 13,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: ExpoStyle.mint,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: ExpoStyle.gold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Text(
                          'COMING IN A LATER SPRINT',
                          style: TextStyle(
                            color: ExpoStyle.deep,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}