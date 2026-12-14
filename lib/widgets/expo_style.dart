import 'package:flutter/material.dart';

import '../models/event.dart';

/// ستايل موحد لكل الصفحات (الرئيسية، الفعاليات، التفاصيل، التنقل)
class ExpoStyle {
  ExpoStyle._();

  // Colors
  static const Color bg = Color(0xFFF7F3EA);
  static const Color ivory = Color(0xFFF5F0E6);
  static const Color ink = Color(0xFF1F2D28);
  static const Color muted = Color(0xFF7C8780);
  static const Color line = Color(0xFFE8E1D5);
  static const Color forest = Color(0xFF0B5D4B);
  static const Color deep = Color(0xFF063D34);
  static const Color night = Color(0xFF052E28);
  static const Color emerald = Color(0xFF0C7660);
  static const Color mint = Color(0xFFE3F1EA);
  static const Color gold = Color(0xFFC9A55F);
  static const Color goldLight = Color(0xFFE7C98E);
  static const Color terracotta = Color(0xFFBD795F);

  // Official images (نفس الروابط بدون تغيير)
  static const String heroImage =
      'https://media.expo2030riyadh.sa/api/public/content/1db429b75df04a5c8186cb0fa8a96c32?v=648c8c40';

  static const String masterplanImage =
      'https://media.expo2030riyadh.sa/api/public/content/e80d9ce07a954604b9912c617148f7e0?v=44d552dd';

  static const List<String> officialImages = [
    'https://media.expo2030riyadh.sa/api/public/content/e80d9ce07a954604b9912c617148f7e0?v=44d552dd',
    'https://media.expo2030riyadh.sa/api/public/content/f786fd35c79547449444ee2a15f62838?v=ef0cf535',
    'https://media.expo2030riyadh.sa/api/public/content/2c985fc1874b4a3da9b22b6701acdc80?v=ac6bf572',
    'https://media.expo2030riyadh.sa/api/public/content/0531df5a1c3240329d7163ae6eac9054?v=c840f539',
    'https://media.expo2030riyadh.sa/api/public/content/7528556dc38a4eafa754491e2fdf81e9?v=8cb3c662',
    'https://media.expo2030riyadh.sa/api/public/content/8a169207feff4ba9a034133ff240832b?v=7ed0e4d3',
  ];

  /// صورة الفعالية الأصلية أولاً، وإذا ما فيها صورة نستخدم صورة رسمية مناسبة
  static String imageFor(ExpoEvent event) {
  final name = event.name.toLowerCase();

  // Designing Healthier Communities
  if (name.contains('designing healthier communities')) {
    return 'https://media.expo2030riyadh.sa/api/public/content/5c9d1f33168a4c719f3ad366e361919d?v=fb151af1';
  }

  // Smart Cities Innovation Talk
  if (name.contains('smart cities innovation talk')) {
    return 'https://media.expo2030riyadh.sa/api/public/content/d8ed83fbbb14492dbb2d09e08a6c9315?v=aa7e3638';
  }

  final original = event.imageAsset.trim();
  if (original.isNotEmpty) return original;

  final category = event.category.toLowerCase();
  final type = event.type.toLowerCase();

  if (category.contains('technology') ||
      type.contains('technology') ||
      type.contains('innovation')) {
    return officialImages[2];
  }
  if (category.contains('planet') ||
      type.contains('environment') ||
      type.contains('sustainability')) {
    return officialImages[3];
  }
  if (category.contains('humanity') || type.contains('community')) {
    return officialImages[4];
  }
  if (category.contains('culture') ||
      type.contains('culture') ||
      type.contains('art')) {
    return officialImages[5];
  }
  if (category.contains('collaboration') ||
      type.contains('collaboration')) {
    return officialImages[1];
  }
  return officialImages[0];
}

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [night, deep, emerald],
  );

  static BoxDecoration cardDecoration({double radius = 20}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: line),
      boxShadow: [
        BoxShadow(
          color: deep.withValues(alpha: 0.06),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}

/// حلقات زخرفية ناعمة للهيدرات
class ExpoRings extends StatelessWidget {
  const ExpoRings({super.key});

  Widget _ring(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: -80,
            child: _ring(
              260,
              ExpoStyle.goldLight.withValues(alpha: 0.22),
            ),
          ),
          Positioned(
            top: -30,
            right: -40,
            child: _ring(
              180,
              Colors.white.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

/// عنوان قسم موحد
class ExpoSectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? eyebrow;
  final String? action;
  final VoidCallback? onAction;
  final String? trailingText;

  const ExpoSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.action,
    this.onAction,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!,
                  style: const TextStyle(
                    color: ExpoStyle.gold,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                title,
                style: const TextStyle(
                  color: ExpoStyle.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  fontFamily: 'Georgia',
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 5),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: ExpoStyle.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailingText != null)
          Text(
            trailingText!,
            style: const TextStyle(
              color: ExpoStyle.muted,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 3, left: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    action!,
                    style: const TextStyle(
                      color: ExpoStyle.emerald,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: ExpoStyle.emerald,
                    size: 15,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}