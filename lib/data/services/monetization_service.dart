import '../models/dealership_profile.dart';

class TierPricing {
  final SubscriptionTier tier;
  final String label;
  final int monthlyFeeNgn;
  final int includedListings;
  final int includedCredits;

  const TierPricing({
    required this.tier,
    required this.label,
    required this.monthlyFeeNgn,
    required this.includedListings,
    required this.includedCredits,
  });
}

class MonetizationService {
  static const List<TierPricing> tiers = [
    TierPricing(
      tier: SubscriptionTier.starter,
      label: 'Starter',
      monthlyFeeNgn: 150000,
      includedListings: 10,
      includedCredits: 25,
    ),
    TierPricing(
      tier: SubscriptionTier.growth,
      label: 'Growth',
      monthlyFeeNgn: 350000,
      includedListings: 40,
      includedCredits: 100,
    ),
    TierPricing(
      tier: SubscriptionTier.pro,
      label: 'Pro',
      monthlyFeeNgn: 750000,
      includedListings: 120,
      includedCredits: 350,
    ),
  ];

  static TierPricing forTier(SubscriptionTier tier) {
    return tiers.firstWhere((element) => element.tier == tier);
  }
}
