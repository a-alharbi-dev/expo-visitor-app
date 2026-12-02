import 'package:cloud_firestore/cloud_firestore.dart';

class ExpoEvent {
  final String id;
  final String name;
  final String description;
  final String category; // Culture | Ideas | Music
  final String type; // e.g. Immersive Show
  final String location;
  final DateTime date;
  final String startTime;
  final int durationMinutes;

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
  });

  factory ExpoEvent.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['date'];
    return ExpoEvent(
      id: doc.id,
      name: (d['name'] ?? '') as String,
      description: (d['description'] ?? '') as String,
      category: (d['category'] ?? 'Culture') as String,
      type: (d['type'] ?? '') as String,
      location: (d['location'] ?? '') as String,
      date: ts is Timestamp ? ts.toDate() : DateTime.now(),
      startTime: (d['startTime'] ?? '') as String,
      durationMinutes: (d['durationMinutes'] ?? 0) as int,
    );
  }

  bool get isToday {
    final n = DateTime.now();
    return date.year == n.year && date.month == n.month && date.day == n.day;
  }

  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
  ];

  String get day => date.day.toString();
  String get monthShort => _months[date.month - 1];
  String get monthTitle =>
      monthShort[0] + monthShort.substring(1).toLowerCase();
}

/// Maps a visitor interest to an event category.
const Map<String, String> interestToCategory = {
  'Technology': 'Ideas',
  'Innovation': 'Ideas',
  'Sustainability': 'Ideas',
  'Art': 'Culture',
  'Heritage': 'Culture',
  'Food': 'Culture',
  'Family': 'Culture',
  'Sports': 'Culture',
  'Music': 'Music',
};
