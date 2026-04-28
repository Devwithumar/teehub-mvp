import 'package:cloud_firestore/cloud_firestore.dart';

import '../mock/demo_market_data.dart';
import '../models/repair_center.dart';

class RepairCenterService {
  final FirebaseFirestore _firestore;

  RepairCenterService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _centers =>
      _firestore.collection('repair_centers');

  Stream<List<RepairCenter>> watchRepairCenters() {
    return _centers.snapshots().map((snapshot) {
      final data = snapshot.docs.map(RepairCenter.fromFirestore).toList();
      if (data.isEmpty) {
        return kDemoRepairCenters;
      }
      data.sort((a, b) {
        final ratingCompare = b.rating.compareTo(a.rating);
        if (ratingCompare != 0) return ratingCompare;
        return a.distanceKm.compareTo(b.distanceKm);
      });
      return data;
    });
  }
}
