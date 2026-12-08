import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import '../models/event.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Loads the Sprint 1 event list from the bundled JSON dataset.
  /// The existing method name is retained so screens need minimal changes.
  Stream<List<ExpoEvent>> getEvents() {
    return Stream.fromFuture(loadEvents());
  }

  Future<List<ExpoEvent>> loadEvents() async {
    final jsonText = await rootBundle.loadString(
      'assets/data/expo_2030_riyadh_sprint1_dataset.json',
    );
    final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
    final rawCategories = decoded['interestCategories'] as List<dynamic>? ?? [];
    final categoryNames = <String, String>{
      for (final item in rawCategories)
        (item as Map<String, dynamic>)['id'].toString():
            item['name'].toString(),
    };
    final rawEvents = decoded['events'] as List<dynamic>? ?? [];

    final events = rawEvents.map((item) {
      final eventMap = Map<String, dynamic>.from(item as Map);
      eventMap['categoryName'] =
          categoryNames[eventMap['categoryId'].toString()] ??
              eventMap['categoryId'];
      return ExpoEvent.fromMap(eventMap);
    }).toList();

    events.sort((a, b) {
      final dateComparison = a.date.compareTo(b.date);
      return dateComparison != 0
          ? dateComparison
          : a.startTime.compareTo(b.startTime);
    });
    return events;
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
}
