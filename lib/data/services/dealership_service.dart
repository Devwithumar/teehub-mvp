import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/dealership_profile.dart';

class DealershipService {
  final FirebaseFirestore _firestore;

  DealershipService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _dealerships =>
      _firestore.collection('dealerships');

  DocumentReference<Map<String, dynamic>> dealershipRef(String uid) =>
      _dealerships.doc(uid);

  Map<String, dynamic> _editableProfileFields(DealershipProfile profile) {
    return {
      'ownerUid': profile.ownerUid,
      'name': profile.name,
      'city': profile.city,
      'state': profile.state,
      'phone': profile.phone,
      'whatsapp': profile.whatsapp,
      'email': profile.email,
      'bio': profile.bio,
      'website': profile.website,
    };
  }

  Stream<DealershipProfile?> watchDealership(String uid) {
    return dealershipRef(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return DealershipProfile.fromFirestore(snapshot);
    });
  }

  Future<DealershipProfile?> getDealership(String uid) async {
    final snapshot = await dealershipRef(uid).get();
    if (!snapshot.exists) return null;
    return DealershipProfile.fromFirestore(snapshot);
  }

  Future<void> upsertDealership(DealershipProfile profile) async {
    final ref = dealershipRef(profile.id);
    final snapshot = await ref.get();
    final payload = <String, dynamic>{
      ..._editableProfileFields(profile),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!snapshot.exists) {
      payload.addAll({
        'tier': DealershipProfile.defaultTier.value,
        'listingCredits': DealershipProfile.defaultListingCredits,
        'verificationStatus': DealershipProfile.defaultVerificationStatus.value,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await ref.set(payload, SetOptions(merge: true));
  }

  Future<void> requestSubscriptionUpgrade({
    required String dealershipId,
    required SubscriptionTier requestedTier,
    required String paymentReference,
  }) async {
    await dealershipRef(dealershipId).collection('subscription_requests').add({
      'requestedTier': requestedTier.value,
      'paymentReference': paymentReference,
      'status': 'pending_review',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> requestListingCreditPurchase({
    required String dealershipId,
    required int credits,
    required String paymentReference,
  }) async {
    await dealershipRef(dealershipId)
        .collection('credit_purchase_requests')
        .add({
      'type': 'credits_top_up_request',
      'credits': credits,
      'paymentReference': paymentReference,
      'status': 'pending_review',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
