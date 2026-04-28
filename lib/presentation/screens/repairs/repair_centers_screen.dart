import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../../data/models/repair_center.dart';
import '../../../data/services/repair_center_service.dart';

class RepairCentersScreen extends StatelessWidget {
  const RepairCentersScreen({super.key});

  Future<void> _launchPhone(String phone) async {
    if (phone.isEmpty) return;
    await launchUrl(Uri.parse('tel:$phone'));
  }

  Future<void> _launchWhatsapp(String whatsapp) async {
    if (whatsapp.isEmpty) return;
    final clean = whatsapp.replaceAll('+', '');
    await launchUrl(
      Uri.parse('https://wa.me/$clean'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = RepairCenterService();
    return Container(
      color: PremiumMinimalistColors.lightGray,
      child: StreamBuilder<List<RepairCenter>>(
        stream: service.watchRepairCenters(),
        builder: (context, snapshot) {
          final centers = snapshot.data ?? const <RepairCenter>[];
          if (centers.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: centers.length,
            itemBuilder: (context, index) {
              final center = centers[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            center.name,
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.w700,
                              color: PremiumMinimalistColors.zinc,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: MidnightDriveColors.deepNavy,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '* ${center.rating.toStringAsFixed(1)}',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${center.location} | ${center.distanceKm.toStringAsFixed(1)} km away',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: center.specialties
                          .map(
                            (specialty) => Chip(
                              label: Text(specialty),
                              labelStyle: AppTextStyles.caption,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _launchPhone(center.phone),
                          icon: const Icon(Icons.call_outlined),
                          label: const Text('Call'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => _launchWhatsapp(center.whatsapp),
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: const Text('Message'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
