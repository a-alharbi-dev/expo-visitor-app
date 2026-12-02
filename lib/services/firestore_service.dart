import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ExpoEvent>> getEvents() {
    return _db.collection('events').orderBy('date').snapshots().map(
          (snap) => snap.docs.map((d) => ExpoEvent.fromDoc(d)).toList(),
        );
  }

  Future<void> saveInterests(String uid, List<String> interests) {
    return _db
        .collection('users')
        .doc(uid)
        .set({'interests': interests}, SetOptions(merge: true));
  }

  Future<List<String>> getInterests(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data();
    if (data == null) return [];
    return List<String>.from(data['interests'] ?? []);
  }

  /// Adds the synthetic demo events (dates are relative to today).
  Future<void> seedEvents() async {
    final now = DateTime.now();
    DateTime d(int plus) => DateTime(now.year, now.month, now.day + plus);
    final items = <Map<String, dynamic>>[
      {
        'name': 'Light of Tomorrow',
        'description':
            'A spectacular journey through light, sound, and the ideas shaping our shared future.',
        'category': 'Culture',
        'type': 'Immersive Show',
        'location': 'Al Wasl Theatre',
        'date': d(0),
        'startTime': '7:30 PM',
        'durationMinutes': 45,
      },
      {
        'name': 'Designing New Worlds',
        'description':
            'Architects and engineers discuss how future cities will be designed.',
        'category': 'Ideas',
        'type': 'Ideas & Innovation',
        'location': 'Foresight Forum',
        'date': d(2),
        'startTime': '4:00 PM',
        'durationMinutes': 60,
      },
      {
        'name': 'Sounds of the Desert',
        'description':
            'Live performances blending traditional instruments with modern music.',
        'category': 'Music',
        'type': 'Music',
        'location': 'Garden Stage',
        'date': d(4),
        'startTime': '8:00 PM',
        'durationMinutes': 90,
      },
      {
        'name': 'Heritage Crafts Walk',
        'description':
            'A guided walk through live demonstrations of Saudi traditional crafts.',
        'category': 'Culture',
        'type': 'Heritage',
        'location': 'Heritage Village',
        'date': d(5),
        'startTime': '10:00 AM',
        'durationMinutes': 50,
      },
      {
        'name': 'Green Futures Talk',
        'description':
            'How sustainability goals are shaping the next decade of innovation.',
        'category': 'Ideas',
        'type': 'Talk',
        'location': 'Sustainability Pavilion',
        'date': d(6),
        'startTime': '5:30 PM',
        'durationMinutes': 40,
      },
    ];
    final batch = _db.batch();
    for (final e in items) {
      final ref = _db.collection('events').doc();
      batch.set(ref, {...e, 'date': Timestamp.fromDate(e['date'] as DateTime)});
    }
    await batch.commit();
  }
}
