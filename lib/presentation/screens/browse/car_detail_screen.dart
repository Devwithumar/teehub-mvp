import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import 'browse_screen.dart';

class CarDetailScreen extends StatelessWidget {
  final DummyListing? listing;

  const CarDetailScreen({super.key, this.listing});

  @override
  Widget build(BuildContext context) {
    final data = listing ??
        const DummyListing(
          id: 'fallback',
          name: 'Sample Car',
          year: 2023,
          price: 50000,
          mileage: 20000,
          location: 'Lagos, NG',
          distanceKm: 3.2,
          bodyType: 'Sedan',
          fuelType: 'Petrol',
        );

    return Scaffold(
      backgroundColor: PremiumMinimalistColors.pureWhite,
      appBar: AppBar(
        backgroundColor: MidnightDriveColors.midnightBlue,
        title: const Text('Car details'),
      ),
      bottomNavigationBar: _buildBottomBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroImage(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${data.name} ${data.year}',
                      style: AppTextStyles.h2,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${data.price.toStringAsFixed(0)}',
                      style: AppTextStyles.price.copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${data.bodyType} | ${data.mileage} km | ${data.location}',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Description',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Verified vehicle listing with inspection-backed details, '
                      'transparent pricing, and seller contact options.',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Key specs',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 8),
                    _buildSpecs(data),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroImage() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: PremiumMinimalistColors.lightGray,
        child: const Center(
          child: Icon(
            Icons.directions_car,
            size: 80,
            color: AppColors.muted,
          ),
        ),
      ),
    );
  }

  Widget _buildSpecs(DummyListing data) {
    final specs = <String, String>{
      'Engine': '2.0L Turbo',
      'Transmission': 'Automatic',
      'Fuel Type': data.fuelType,
      'Body Type': data.bodyType,
      'Color': 'Black',
    };

    return Column(
      children: specs.entries
          .map(
            (e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    e.key,
                    style: AppTextStyles.body,
                  ),
                  Text(
                    e.value,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: PremiumMinimalistColors.zinc,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: MidnightDriveColors.deepNavy,
        border: Border(
          top: BorderSide(color: Colors.black26),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added to compare (demo)')),
                );
              },
              child: const Text('Add to compare'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Contact seller flow (demo only)'),
                  ),
                );
              },
              child: const Text('Contact seller'),
            ),
          ),
        ],
      ),
    );
  }
}
