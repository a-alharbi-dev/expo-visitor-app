import 'package:cloud_firestore/cloud_firestore.dart';

/// Expo visitor event mapped from the Sprint 1 JSON dataset.
class ExpoEvent {
  final String id;
  final String name;
  final String shortDescription;
  final String description;
  final String categoryId;
  final String category;
  final String type;
  final String location;
  final String zone;
  final DateTime date;
  final String startTime;
  final String endTime;
  final int durationMinutes;
  final String imageUrl;
  final List<String> tags;
  final bool isFeatured;

  const ExpoEvent({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.type,
    required this.location,
    required this.date,
    required this.startTime,
    required this.durationMinutes,
    this.shortDescription = '',
    this.categoryId = '',
    this.zone = '',
    this.endTime = '',
    this.imageUrl = '',
    this.tags = const [],
    this.isFeatured = false,
  });

  factory ExpoEvent.fromMap(Map<String, dynamic> data) {
    final rawDate = data['date'];
    final parsedDate = rawDate is Timestamp
        ? rawDate.toDate()
        : DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime(2030, 10, 1);
    final rawTags = data['tags'];
    final tags = rawTags is List
        ? rawTags.map((tag) => tag.toString()).toList()
        : <String>[];

    return ExpoEvent(
      id: (data['id'] ?? '').toString(),
      name: (data['title'] ?? data['name'] ?? '').toString(),
      shortDescription: (data['shortDescription'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      categoryId: (data['categoryId'] ?? '').toString(),
      category: (data['categoryName'] ?? data['category'] ?? data['categoryId'] ?? '').toString(),
      type: (data['categoryName'] ?? data['categoryId'] ?? '').toString(),
      location: (data['venueName'] ?? data['location'] ?? '').toString(),
      zone: (data['zone'] ?? '').toString(),
      date: parsedDate,
      startTime: (data['startTime'] ?? '').toString(),
      endTime: (data['endTime'] ?? '').toString(),
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 0,
      imageUrl: (data['imageUrl'] ?? '').toString(),
      tags: tags,
      isFeatured: data['isFeatured'] == true,
    );
  }

  factory ExpoEvent.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return ExpoEvent.fromMap({...?doc.data(), 'id': doc.id});
  }

  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
  ];

  String get imageAsset {
    // Prefer each event's own image URL from Firestore to avoid reusing artwork.
    if (imageUrl.trim().isNotEmpty) return imageUrl;
    // Official Expo 2030 Riyadh media-centre gallery photos (Sitecore originals).
    const gallery = [
      'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/0c8eb7e97845466db08cbd5cc167275f?v=58209e9d',
      'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/86f0ad7c5ee549b7bbe78a50dc4745cb?v=4570f1f6',
      'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/6d0f6877934a49779e85e8432588c702?v=a7d077cc',
      'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/7e8a41468d5040d9a389bd7e2840fa52?v=f69cec8b',
      'https://rex-p-001.sitecorecontenthub.cloud/api/public/content/a69429c6b976432cb89f249adbf8e04?v=59bd1ef2',
    ];
    const eventOrder = {
      'evt_001': 0,
      'evt_002': 1,
      'evt_003': 2,
      'evt_004': 3,
      'evt_005': 4,
      'evt_006': 0,
      'evt_007': 1,
      'evt_008': 2,
      'evt_009': 3,
      'evt_010': 4,
    };
    final index = eventOrder[id];
    return index == null ? gallery.first : gallery[index];
  }

  String get timeRange => endTime.isEmpty ? startTime : '$startTime - $endTime';

  String get day => date.day.toString();
  String get monthShort => _months[date.month - 1];
  String get monthTitle =>
      monthShort[0] + monthShort.substring(1).toLowerCase();
}

/// The dataset's five interest IDs are also the event category IDs.
const Map<String, String> interestToCategory = {
  'technology': 'technology',
  'planet': 'planet',
  'humanity': 'humanity',
  'culture': 'culture',
  'collaboration': 'collaboration',
  // Keep older saved preference values working during the transition.
  'Technology': 'technology',
  'Innovation': 'technology',
  'Sustainability': 'planet',
  'Art': 'culture',
  'Heritage': 'culture',
  'Food': 'culture',
  'Family': 'humanity',
  'Sports': 'humanity',
  'Music': 'culture',
};
