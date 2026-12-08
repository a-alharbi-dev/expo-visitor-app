import 'package:flutter/material.dart';
import '../models/event.dart';
import '../theme.dart';
import '../widgets/common.dart';

class EventDetailsScreen extends StatelessWidget {
  final ExpoEvent event;
  const EventDetailsScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final e = event;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                EventArt(
                  height: 260,
                  child: SafeArea(
                    child: Stack(
                      children: [
                        const Positioned(left: 16, top: 8, child: BackCircle()),
                        Positioned(
                          left: 20,
                          bottom: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(e.type.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 9,
                                    letterSpacing: 1,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e.day} ${e.monthTitle}'.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w800,
                              color: AppColors.green)),
                      const SizedBox(height: 8),
                      Text(e.name,
                          style: const TextStyle(
                              fontSize: 32,
                              height: 1.1,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                      const SizedBox(height: 12),
                      Text(e.description,
                          style: const TextStyle(
                              color: AppColors.muted, height: 1.45)),
                      if (e.zone.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.place_outlined, size: 16, color: AppColors.green),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(e.zone,
                                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: const BoxDecoration(
                          border: Border.symmetric(
                              horizontal: BorderSide(color: AppColors.line)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                                child: _info(Icons.calendar_today_outlined,
                                    'DATE & TIME',
                                    '${e.day} ${e.monthTitle} · ${e.startTime}${e.endTime.isEmpty ? '' : ' - ${e.endTime}'}')),
                            Container(
                                width: 1, height: 36, color: AppColors.line),
                            const SizedBox(width: 14),
                            Expanded(
                                child: _info(Icons.map_outlined, 'LOCATION',
                                    e.location)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text('About this event',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                      const SizedBox(height: 8),
                      Text(e.description,
                          style: const TextStyle(
                              color: AppColors.muted, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Free with day pass',
                          style: TextStyle(
                              fontSize: 10, color: AppColors.green)),
                      const SizedBox(height: 2),
                      Text('${e.durationMinutes} minutes',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 170,
                    child: PrimaryButton(
                      label: 'Add to Plan',
                      onPressed: () => showMessage(
                          context, 'Plan feature comes in a later sprint'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String label, String value) => Row(
        children: [
          Icon(icon, size: 20, color: AppColors.green),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 8,
                        letterSpacing: 0.8,
                        color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
              ],
            ),
          ),
        ],
      );
}
