import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/event.dart';
import '../widgets/common.dart';
import '../widgets/expo_style.dart';

class EventDetailsScreen extends StatelessWidget {
  final ExpoEvent event;

  const EventDetailsScreen({
    super.key,
    required this.event,
  });

  @override
  Widget build(BuildContext context) {
    final e = event;

    final date = '${e.day} ${e.monthTitle}';
    final time = e.timeRange.isNotEmpty ? e.timeRange : e.startTime;

    final location = e.location.trim().isNotEmpty
        ? e.location
        : (e.zone.trim().isNotEmpty ? e.zone : 'To be announced');

    return Scaffold(
      backgroundColor: ExpoStyle.bg,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  _hero(context, e),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 35),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _eventHeading(e, date),

                        const SizedBox(height: 24),

                        _intro(e),

                        const SizedBox(height: 30),

                        const ExpoSectionTitle(
                          title: 'Event information',
                          subtitle: 'Everything you need to know',
                        ),

                        const SizedBox(height: 16),

                        _informationGrid(
                          date: date,
                          time: time,
                          location: location,
                          duration: e.durationMinutes,
                        ),

                        if (e.zone.trim().isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _zoneInformation(e.zone),
                        ],

                        const SizedBox(height: 34),

                        const ExpoSectionTitle(
                          title: 'About this experience',
                          subtitle: 'Discover what awaits you',
                        ),

                        const SizedBox(height: 14),

                        Text(
                          e.description.trim().isNotEmpty
                              ? e.description
                              : e.shortDescription,
                          style: const TextStyle(
                            color: Color(0xFF5E6A64),
                            fontSize: 13.5,
                            height: 1.85,
                            letterSpacing: 0.1,
                          ),
                        ),

                        const SizedBox(height: 30),

                        _closingDetail(),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            _bottomAction(context, e.durationMinutes),
          ],
        ),
      ),
    );
  }

  // HERO IMAGE

  Widget _hero(BuildContext context, ExpoEvent e) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(34),
      ),
      child: EventArt(
        height: 370,
        imageAsset: ExpoStyle.imageFor(e),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ExpoStyle.night.withValues(alpha: 0.70),
                    Colors.transparent,
                    ExpoStyle.deep.withValues(alpha: 0.88),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),

            SafeArea(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    top: 12,
                    left: 20,
                    child: _backButton(context),
                  ),

                  Positioned(
                    left: 22,
                    right: 22,
                    bottom: 24,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: ExpoStyle.goldLight,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            e.type.toUpperCase(),
                            style: const TextStyle(
                              color: ExpoStyle.deep,
                              fontSize: 9,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),

                        const Spacer(),

                        const Text(
                          'EXPO 2030  /  RIYADH',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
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

  Widget _backButton(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.16),
      shape: CircleBorder(
        side: BorderSide(
          color: Colors.white.withValues(alpha: 0.40),
        ),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.maybePop(context),
        child: const SizedBox(
          width: 43,
          height: 43,
          child: Icon(
            Icons.arrow_back_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }

  // EVENT TITLE

  Widget _eventHeading(ExpoEvent e, String date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 25,
              height: 2,
              color: ExpoStyle.gold,
            ),
            const SizedBox(width: 9),
            Text(
              date.toUpperCase(),
              style: const TextStyle(
                color: ExpoStyle.emerald,
                fontSize: 10,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),

        const SizedBox(height: 13),

        Text(
          e.name,
          style: const TextStyle(
            color: ExpoStyle.ink,
            fontSize: 31,
            height: 1.17,
            letterSpacing: -0.8,
            fontWeight: FontWeight.w700,
            fontFamily: 'Georgia',
          ),
        ),

        const SizedBox(height: 13),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: ExpoStyle.mint,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome_outlined,
                color: ExpoStyle.forest,
                size: 14,
              ),
              const SizedBox(width: 7),
              Text(
                e.category,
                style: const TextStyle(
                  color: ExpoStyle.deep,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // SHORT INTRODUCTION

  Widget _intro(ExpoEvent e) {
    final intro = e.shortDescription.trim().isNotEmpty
        ? e.shortDescription
        : e.description;

    return Container(
      padding: const EdgeInsets.only(left: 16),
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(
            color: ExpoStyle.gold,
            width: 2.5,
          ),
        ),
      ),
      child: Text(
        intro,
        style: const TextStyle(
          color: Color(0xFF4F5C56),
          fontSize: 14.5,
          height: 1.75,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // INFORMATION

  Widget _informationGrid({
    required String date,
    required String time,
    required String location,
    required int duration,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _informationItem(
                icon: Icons.calendar_today_outlined,
                label: 'DATE',
                value: date,
                accent: ExpoStyle.gold,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _informationItem(
                icon: Icons.schedule_rounded,
                label: 'TIME',
                value: time.isNotEmpty ? time : 'To be announced',
                accent: ExpoStyle.emerald,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        _informationItem(
          icon: Icons.location_on_outlined,
          label: 'LOCATION',
          value: location,
          accent: ExpoStyle.terracotta,
          fullWidth: true,
        ),

        const SizedBox(height: 12),

        _informationItem(
          icon: Icons.timelapse_rounded,
          label: 'DURATION',
          value: '$duration minutes',
          accent: ExpoStyle.gold,
          fullWidth: true,
        ),
      ],
    );
  }

  Widget _informationItem({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      decoration: ExpoStyle.cardDecoration(radius: 18),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 18,
              color: accent,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: ExpoStyle.muted,
                    fontSize: 8.5,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ExpoStyle.ink,
                    fontSize: 12.5,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _zoneInformation(String zone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: ExpoStyle.mint.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.explore_outlined,
            size: 17,
            color: ExpoStyle.forest,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Expo zone: $zone',
              style: const TextStyle(
                color: ExpoStyle.deep,
                fontSize: 11.5,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM SIGNATURE

  Widget _closingDetail() {
    return Row(
      children: [
        Container(
          width: 32,
          height: 1.5,
          color: ExpoStyle.gold,
        ),
        const SizedBox(width: 10),
        const Text(
          'A WORLD OF EXPERIENCES',
          style: TextStyle(
            color: ExpoStyle.muted,
            fontSize: 8.5,
            letterSpacing: 1.7,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // FIXED BOTTOM ACTION

  Widget _bottomAction(BuildContext context, int duration) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: ExpoStyle.line),
        ),
        boxShadow: [
          BoxShadow(
            color: ExpoStyle.deep.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'EXPERIENCE DURATION',
                    style: TextStyle(
                      color: ExpoStyle.muted,
                      fontSize: 8.5,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '$duration minutes',
                    style: const TextStyle(
                      color: ExpoStyle.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            SizedBox(
              height: 54,
              width: 178,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [ExpoStyle.emerald, ExpoStyle.deep],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: ExpoStyle.emerald.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    showMessage(
                      context,
                      'Plan feature comes in a later sprint',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Add to Plan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 17,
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