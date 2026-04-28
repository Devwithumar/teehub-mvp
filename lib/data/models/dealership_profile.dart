import 'package:cloud_firestore/cloud_firestore.dart';

enum DealershipVerificationStatus {
  pending,
  verified,
  rejected,
}

extension DealershipVerificationStatusX on DealershipVerificationStatus {
  String get value {
    switch (this) {
      case DealershipVerificationStatus.pending:
        return 'pending';
      case DealershipVerificationStatus.verified:
        return 'verified';
      case DealershipVerificationStatus.rejected:
        return 'rejected';
    }
  }

  static DealershipVerificationStatus fromValue(String? value) {
    switch (value) {
      case 'verified':
        return DealershipVerificationStatus.verified;
      case 'rejected':
        return DealershipVerificationStatus.rejected;
      case 'pending':
      default:
        return DealershipVerificationStatus.pending;
    }
  }
}

enum SubscriptionTier {
  starter,
  growth,
  pro,
}

extension SubscriptionTierX on SubscriptionTier {
  String get value {
    switch (this) {
      case SubscriptionTier.starter:
        return 'starter';
      case SubscriptionTier.growth:
        return 'growth';
      case SubscriptionTier.pro:
        return 'pro';
    }
  }

  static SubscriptionTier fromValue(String? value) {
    switch (value) {
      case 'growth':
        return SubscriptionTier.growth;
      case 'pro':
        return SubscriptionTier.pro;
      case 'starter':
      default:
        return SubscriptionTier.starter;
    }
  }
}

class DealershipProfile {
  static const SubscriptionTier defaultTier = SubscriptionTier.starter;
  static const int defaultListingCredits = 25;
  static const DealershipVerificationStatus defaultVerificationStatus =
      DealershipVerificationStatus.pending;

  final String id;
  final String ownerUid;
  final String name;
  final String city;
  final String state;
  final String phone;
  final String whatsapp;
  final String email;
  final String bio;
  final String website;
  final SubscriptionTier tier;
  final int listingCredits;
  final DealershipVerificationStatus verificationStatus;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const DealershipProfile({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.city,
    required this.state,
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.bio,
    required this.website,
    this.tier = defaultTier,
    this.listingCredits = defaultListingCredits,
    this.verificationStatus = defaultVerificationStatus,
    this.createdAt,
    this.updatedAt,
  });

  bool get isVerified =>
      verificationStatus == DealershipVerificationStatus.verified;

  String get locationLabel => '$city, $state';

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'name': name,
      'city': city,
      'state': state,
      'phone': phone,
      'whatsapp': whatsapp,
      'email': email,
      'bio': bio,
      'website': website,
      'tier': tier.value,
      'listingCredits': listingCredits,
      'verificationStatus': verificationStatus.value,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory DealershipProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return DealershipProfile(
      id: doc.id,
      ownerUid: (map['ownerUid'] as String?) ?? doc.id,
      name: (map['name'] as String?) ?? '',
      city: (map['city'] as String?) ?? 'Lagos',
      state: (map['state'] as String?) ?? 'Lagos',
      phone: (map['phone'] as String?) ?? '',
      whatsapp: (map['whatsapp'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      bio: (map['bio'] as String?) ?? '',
      website: (map['website'] as String?) ?? '',
      tier: SubscriptionTierX.fromValue(map['tier'] as String?),
      listingCredits:
          (map['listingCredits'] as num?)?.toInt() ?? defaultListingCredits,
      verificationStatus: DealershipVerificationStatusX.fromValue(
        map['verificationStatus'] as String?,
      ),
      createdAt: map['createdAt'] as Timestamp?,
      updatedAt: map['updatedAt'] as Timestamp?,
    );
  }
}
