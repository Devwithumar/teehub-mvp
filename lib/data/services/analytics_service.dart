import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  final FirebaseFirestore _firestore;

  AnalyticsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> logMarketplaceEvent(
    String eventName, {
    String? userId,
    Map<String, Object?> parameters = const {},
  }) async {
    final sanitizedAnalyticsParams = <String, Object>{};
    for (final entry in parameters.entries) {
      final value = entry.value;
      if (value is Object) {
        sanitizedAnalyticsParams[entry.key] = value;
      }
    }

    try {
      await _analytics.logEvent(
        name: eventName,
        parameters: sanitizedAnalyticsParams,
      );
    } catch (_) {
      // Keep analytics optional in local/dev builds.
    }

    try {
      await _firestore.collection('analytics_events').add({
        'eventName': eventName,
        'userId': userId,
        'parameters': parameters,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Analytics event write failed: $e');
      }
    }
  }
}
