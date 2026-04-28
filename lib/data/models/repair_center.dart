import 'package:cloud_firestore/cloud_firestore.dart';

class RepairCenter {
  final String id;
  final String name;
  final String location;
  final String phone;
  final String whatsapp;
  final String email;
  final double rating;
  final bool isVerified;
  final List<String> specialties;
  final double distanceKm;
  final Timestamp? createdAt;

  const RepairCenter({
    required this.id,
    required this.name,
    required this.location,
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.rating,
    this.isVerified = true,
    this.specialties = const [],
    this.distanceKm = 0,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': location,
      'phone': phone,
      'whatsapp': whatsapp,
      'email': email,
      'rating': rating,
      'isVerified': isVerified,
      'specialties': specialties,
      'distanceKm': distanceKm,
      'createdAt': createdAt,
    };
  }

  factory RepairCenter.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? {};
    return RepairCenter(
      id: doc.id,
      name: (map['name'] as String?) ?? 'Repair Center',
      location: (map['location'] as String?) ?? 'Lagos, NG',
      phone: (map['phone'] as String?) ?? '',
      whatsapp: (map['whatsapp'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      isVerified: (map['isVerified'] as bool?) ?? true,
      specialties: (map['specialties'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toList(),
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
      createdAt: map['createdAt'] as Timestamp?,
    );
  }
}
