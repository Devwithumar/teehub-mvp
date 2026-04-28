import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/car_listing.dart';

class ListingService {
  final FirebaseFirestore _firestore;

  ListingService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _listings =>
      _firestore.collection('listings');

  String newListingId() => _listings.doc().id;

  Stream<List<CarListing>> watchPublishedListings() {
    return _listings
        .where('published', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final data = snapshot.docs.map(CarListing.fromFirestore).toList();

      data.sort((a, b) {
        final featuredCompare =
            (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0);
        if (featuredCompare != 0) return featuredCompare;
        final verificationCompare =
            b.verificationLevel.index.compareTo(a.verificationLevel.index);
        if (verificationCompare != 0) return verificationCompare;
        return b.year.compareTo(a.year);
      });

      return data;
    });
  }

  Stream<List<CarListing>> watchDealershipListings(String dealershipId) {
    return _listings
        .where('dealershipId', isEqualTo: dealershipId)
        .snapshots()
        .map((snapshot) {
      final data = snapshot.docs.map(CarListing.fromFirestore).toList();
      data.sort((a, b) => b.year.compareTo(a.year));
      return data;
    });
  }

  Future<void> upsertListing(CarListing listing) async {
    final ref =
        listing.id.isEmpty ? _listings.doc() : _listings.doc(listing.id);
    final snapshot = await ref.get();
    final payload = <String, dynamic>{
      ...listing.copyWith(id: ref.id).toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!snapshot.exists) {
      payload['createdAt'] = FieldValue.serverTimestamp();
    } else {
      payload.remove('createdAt');
    }

    await ref.set(payload, SetOptions(merge: true));
  }

  Future<void> deleteListing(String listingId) async {
    await _listings.doc(listingId).delete();
  }

  Future<void> reportListing({
    required String listingId,
    required String userId,
    required String reason,
  }) async {
    await _firestore.collection('listing_reports').add({
      'listingId': listingId,
      'userId': userId,
      'reason': reason,
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
