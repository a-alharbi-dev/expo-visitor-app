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
    const artwork = {
      'evt_001': 'https://origine.cite-sciences.fr/fileadmin/_processed_/5/2/csm_2_Zero-One_AI_Ph-Levy-EPPDCSI_1c364fc8f8.jpg',
      'evt_002': 'https://imgsrv2.voi.id/moxyLz9bqeQ7PovGBiwa_WKtXvddhV8HbMBO8dQ1eKg/auto/1280/853/sm/1/bG9jYWw6Ly8vcHVibGlzaGVycy81MjIwMDcvMjAyNTEwMDgyMTM2LW1haW4uY3JvcHBlZF8xNzU5OTM0MjMyLmpwZWc.jpg',
      'evt_003': 'https://www.fm-middleeast.com/cloud/2021/08/02/WETEX-Solar-panel-1-scaled.jpeg',
      'evt_004': 'https://kureansiklopedi.com/_next/image?q=75&url=https%3A%2F%2Fcdn.t3pedia.org%2Fmedia%2Fuploads%2F2026%2F03%2F08%2FyGK7BcSh0knps3aK7YL6fgQfmHTDTbOa.png&w=1280',
      'evt_005': 'https://innoaward.taiwan-healthcare.org/data/tmp/20250206/202502069akfto.jpg',
      'evt_006': 'https://proxichantier.fr/storage/2025/10/entree-batiment-rampe-fauteuil-roulant.png',
      'evt_007': 'https://portalcdn.spa.gov.sa/backend/original/202511/T7h841FSv5AfMBgP48tdviwna3TBIrLW1k1jNhZH.jpg',
      'evt_008': 'https://www.artofliving.org/sites/www.artofliving.org/files/styles/original_image/public/wysiwyg_imageupload/Worldculturefestival2016.jpg?itok=kk4xiYOW',
      'evt_009': 'https://static.wixstatic.com/media/b8e1fa_8223183dc6fd4033b793991573e18208~mv2.jpg/v1/fill/w_838%2Ch_559%2Cal_c%2Cq_85%2Cusm_0.66_1.00_0.01%2Cenc_avif%2Cquality_auto/b8e1fa_8223183dc6fd4033b793991573e18208~mv2.jpg',
      'evt_010': 'https://www.jacobs.com/sites/default/files/styles/horizontal_card/public/2025-07/iStock-1293325404_edited%202.jpg?h=2e111cc1&itok=BTNrE_Fm',
    };
    return artwork[id] ?? '';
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
