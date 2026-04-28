import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'analytics_service.dart';

enum LeadEventType {
  listingView,
  callTap,
  whatsappTap,
  emailTap,
}

extension LeadEventTypeX on LeadEventType {
  String get value {
    switch (this) {
      case LeadEventType.listingView:
        return 'listing_view';
      case LeadEventType.callTap:
        return 'call_tap';
      case LeadEventType.whatsappTap:
        return 'whatsapp_tap';
      case LeadEventType.emailTap:
        return 'email_tap';
    }
  }
}

class LeadService {
  final FirebaseFirestore _firestore;
  final AnalyticsService _analyticsService;

  LeadService({
    FirebaseFirestore? firestore,
    AnalyticsService? analyticsService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _analyticsService = analyticsService ?? AnalyticsService();

  Future<void> trackLeadEvent({
    required LeadEventType eventType,
    required String listingId,
    required String dealershipId,
    required String? userId,
    Map<String, Object?> metadata = const {},
  }) async {
    await _analyticsService.logMarketplaceEvent(
      eventType.value,
      userId: userId,
      parameters: {
        'listingId': listingId,
        'dealershipId': dealershipId,
      },
    );

    if (userId == null) {
      return;
    }

    final payload = <String, dynamic>{
      'eventType': eventType.value,
      'listingId': listingId,
      'dealershipId': dealershipId,
      'userId': userId,
      'metadata': metadata,
      'createdAt': FieldValue.serverTimestamp(),
    };

    try {
      await _firestore.collection('lead_events').add(payload);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Lead event write failed: $e');
      }
    }
  }
}
