import 'package:cloud_firestore/cloud_firestore.dart';

class SavedSearch {
  final String id;
  final String userId;
  final String query;
  final String? bodyType;
  final double? minPriceNgn;
  final double? maxPriceNgn;
  final String? location;
  final bool notificationsEnabled;
  final Timestamp? createdAt;

  const SavedSearch({
    required this.id,
    required this.userId,
    required this.query,
    this.bodyType,
    this.minPriceNgn,
    this.maxPriceNgn,
    this.location,
    this.notificationsEnabled = true,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'query': query,
      'bodyType': bodyType,
      'minPriceNgn': minPriceNgn,
      'maxPriceNgn': maxPriceNgn,
      'location': location,
      'notificationsEnabled': notificationsEnabled,
      'createdAt': createdAt,
    };
  }

  factory SavedSearch.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    return SavedSearch(
      id: doc.id,
      userId: (map['userId'] as String?) ?? '',
      query: (map['query'] as String?) ?? '',
      bodyType: map['bodyType'] as String?,
      minPriceNgn: (map['minPriceNgn'] as num?)?.toDouble(),
      maxPriceNgn: (map['maxPriceNgn'] as num?)?.toDouble(),
      location: map['location'] as String?,
      notificationsEnabled: (map['notificationsEnabled'] as bool?) ?? true,
      createdAt: map['createdAt'] as Timestamp?,
    );
  }
}
