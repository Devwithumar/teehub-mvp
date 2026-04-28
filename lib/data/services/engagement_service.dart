import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/car_listing.dart';
import '../models/saved_search.dart';

class EngagementService {
  final FirebaseFirestore _firestore;

  EngagementService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _userSavedListingsRef(String uid) =>
      _firestore.collection('users').doc(uid).collection('saved_listings');

  CollectionReference<Map<String, dynamic>> _userSavedSearchesRef(String uid) =>
      _firestore.collection('users').doc(uid).collection('saved_searches');

  Stream<List<CarListing>> watchSavedListings(String uid) {
    return _userSavedListingsRef(uid)
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final map = doc.data();
        return CarListing(
          id: doc.id,
          dealershipId: (map['dealershipId'] as String?) ?? '',
          dealershipName: (map['dealershipName'] as String?) ?? '',
          name: (map['name'] as String?) ?? '',
          make: (map['make'] as String?) ?? '',
          model: (map['model'] as String?) ?? '',
          year: (map['year'] as num?)?.toInt() ?? 2023,
          priceNgn: (map['priceNgn'] as num?)?.toDouble() ?? 0,
          mileageKm: (map['mileageKm'] as num?)?.toInt() ?? 0,
          location: (map['location'] as String?) ?? '',
          bodyType: (map['bodyType'] as String?) ?? 'Sedan',
          fuelType: (map['fuelType'] as String?) ?? 'Petrol',
          transmission: (map['transmission'] as String?) ?? 'Automatic',
          trimLevel: (map['trimLevel'] as String?) ?? 'Standard',
          optionPackage: (map['optionPackage'] as String?) ?? 'Base',
          engineHealth: (map['engineHealth'] as String?) ?? 'Good',
          conditionGrade: (map['conditionGrade'] as String?) ?? 'Clean',
          drivetrain: (map['drivetrain'] as String?) ?? '2WD',
          description: (map['description'] as String?) ?? '',
          featureHighlights: (map['featureHighlights'] as List<dynamic>? ?? [])
              .whereType<String>()
              .toList(),
          imageUrls: (map['imageUrls'] as List<dynamic>? ?? [])
              .whereType<String>()
              .toList(),
          phone: (map['phone'] as String?) ?? '',
          whatsapp: (map['whatsapp'] as String?) ?? '',
          email: (map['email'] as String?) ?? '',
          isFeatured: (map['isFeatured'] as bool?) ?? false,
          published: true,
          distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
          priceConfidence: (map['priceConfidence'] as num?)?.toDouble() ?? 0,
        );
      }).toList();
    });
  }

  Stream<Set<String>> watchSavedListingIds(String uid) {
    return _userSavedListingsRef(uid).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => doc.id).toSet(),
        );
  }

  Future<bool> isListingSaved(String uid, String listingId) async {
    final snapshot = await _userSavedListingsRef(uid).doc(listingId).get();
    return snapshot.exists;
  }

  Future<void> toggleSavedListing({
    required String uid,
    required CarListing listing,
  }) async {
    final ref = _userSavedListingsRef(uid).doc(listing.id);
    final snapshot = await ref.get();
    if (snapshot.exists) {
      await ref.delete();
      return;
    }
    await ref.set({
      'dealershipId': listing.dealershipId,
      'dealershipName': listing.dealershipName,
      'name': listing.name,
      'make': listing.make,
      'model': listing.model,
      'year': listing.year,
      'priceNgn': listing.priceNgn,
      'mileageKm': listing.mileageKm,
      'location': listing.location,
      'bodyType': listing.bodyType,
      'fuelType': listing.fuelType,
      'transmission': listing.transmission,
      'trimLevel': listing.trimLevel,
      'optionPackage': listing.optionPackage,
      'engineHealth': listing.engineHealth,
      'conditionGrade': listing.conditionGrade,
      'drivetrain': listing.drivetrain,
      'description': listing.description,
      'featureHighlights': listing.featureHighlights,
      'imageUrls': listing.imageUrls,
      'phone': listing.phone,
      'whatsapp': listing.whatsapp,
      'email': listing.email,
      'isFeatured': listing.isFeatured,
      'distanceKm': listing.distanceKm,
      'priceConfidence': listing.priceConfidence,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<SavedSearch>> watchSavedSearches(String uid) {
    return _userSavedSearchesRef(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map(SavedSearch.fromFirestore).toList();
    });
  }

  Future<void> saveSearch(SavedSearch search) async {
    final ref = _userSavedSearchesRef(search.userId).doc();
    await ref.set({
      ...search.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteSavedSearch({
    required String uid,
    required String savedSearchId,
  }) async {
    await _userSavedSearchesRef(uid).doc(savedSearchId).delete();
  }

  Future<void> createPriceAlert({
    required String uid,
    required String listingId,
    required double targetPriceNgn,
  }) async {
    await _firestore.collection('price_alerts').add({
      'userId': uid,
      'listingId': listingId,
      'targetPriceNgn': targetPriceNgn,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
