import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import '../models/user_role.dart';

class UserProfileService {
  static const String _usersCollection = 'users';

  final FirebaseFirestore _firestore;

  UserProfileService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(_usersCollection);

  DocumentReference<Map<String, dynamic>> profileRef(String uid) =>
      _users.doc(uid);

  Stream<UserProfile?> watchProfile(String uid) {
    return profileRef(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      if (data == null) return null;
      return UserProfile.fromMap(data);
    });
  }

  Future<UserProfile?> getProfile(String uid) async {
    final snapshot = await profileRef(uid).get();
    if (!snapshot.exists) return null;
    final data = snapshot.data();
    if (data == null) return null;
    return UserProfile.fromMap(data);
  }

  Future<void> upsertProfile({
    required String uid,
    required String email,
    required String name,
    required String location,
    UserRole role = UserRole.buyer,
  }) async {
    final doc = profileRef(uid);
    final existing = await doc.get();

    final payload = <String, dynamic>{
      'uid': uid,
      'email': email,
      'name': name.trim().isEmpty
          ? (email.contains('@') ? email.split('@').first : 'teehub_user')
          : name.trim(),
      'location': location.trim().isEmpty ? 'Nigeria' : location.trim(),
      'role': role.value,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!existing.exists) {
      payload['createdAt'] = FieldValue.serverTimestamp();
    }

    await doc.set(payload, SetOptions(merge: true));
  }

  Future<void> syncFromFirebaseUser(
    User user, {
    String? fallbackLocation,
  }) async {
    final existing = await getProfile(user.uid);
    await upsertProfile(
      uid: user.uid,
      email: user.email ?? '',
      name: user.displayName ?? existing?.name ?? '',
      location: existing?.location ?? fallbackLocation ?? 'Nigeria',
      role: existing?.role ?? UserRole.buyer,
    );
  }
}
