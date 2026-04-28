import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/car_listing.dart';

class ListingCard extends StatelessWidget {
  final CarListing listing;
  final VoidCallback onTap;
  final bool showDealer;

  const ListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.showDealer = true,
  });

  String _trustLabel(CarListing listing) {
    switch (listing.verificationLevel) {
      case VerificationLevel.inspected:
        return 'Inspected';
      case VerificationLevel.dealerVerified:
        return 'Verified dealer';
      case VerificationLevel.none:
        return 'Unverified';
    }
  }

  Color _trustColor(CarListing listing) {
    switch (listing.verificationLevel) {
      case VerificationLevel.inspected:
        return PremiumMinimalistColors.forestGreen;
      case VerificationLevel.dealerVerified:
        return MidnightDriveColors.primaryBlue;
      case VerificationLevel.none:
        return PremiumMinimalistColors.slateGray;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        color: PremiumMinimalistColors.pureWhite,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'listing_${listing.id}',
                      child: CachedNetworkImage(
                        imageUrl: listing.heroImageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, _) => Container(
                          color: PremiumMinimalistColors.lightGray,
                        ),
                        errorWidget: (context, _, __) => Container(
                          color: PremiumMinimalistColors.lightGray,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          listing.bodyType,
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _trustColor(listing),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _trustLabel(listing),
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${listing.name} ${listing.year}',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: PremiumMinimalistColors.zinc,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.naira(listing.priceNgn),
                    style: AppTextStyles.price.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${listing.mileageKm} km | ${listing.transmission}',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${listing.trimLevel} | ${listing.optionPackage}',
                    style: AppTextStyles.caption.copyWith(
                      color: MidnightDriveColors.deepNavy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${listing.location} | ${listing.distanceKm.toStringAsFixed(1)} km',
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (showDealer) ...[
                    const SizedBox(height: 2),
                    Text(
                      listing.dealershipName,
                      style: AppTextStyles.caption.copyWith(
                        color: MidnightDriveColors.deepNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
