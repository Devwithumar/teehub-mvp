import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/car_listing.dart';
import '../../../data/services/engagement_service.dart';
import '../../../data/services/lead_service.dart';
import '../../../data/services/listing_service.dart';

class CarDetailScreen extends StatefulWidget {
  final CarListing? listing;

  const CarDetailScreen({super.key, this.listing});

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen> {
  final EngagementService _engagementService = EngagementService();
  final LeadService _leadService = LeadService();
  final ListingService _listingService = ListingService();

  bool _saved = false;
  bool _saving = false;

  User? get _currentUser => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    if (widget.listing != null) {
      _initSavedState();
      unawaited(_trackView());
    }
  }

  Future<void> _initSavedState() async {
    final listing = widget.listing;
    final user = _currentUser;
    if (user == null || listing == null) return;
    final saved = await _engagementService.isListingSaved(user.uid, listing.id);
    if (!mounted) return;
    setState(() => _saved = saved);
  }

  Future<void> _trackView() async {
    final listing = widget.listing;
    if (listing == null) return;
    await _leadService.trackLeadEvent(
      eventType: LeadEventType.listingView,
      listingId: listing.id,
      dealershipId: listing.dealershipId,
      userId: _currentUser?.uid,
    );
  }

  Future<void> _toggleSave() async {
    final listing = widget.listing;
    final user = _currentUser;
    if (listing == null) return;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to save listings.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await _engagementService.toggleSavedListing(
          uid: user.uid, listing: listing);
      final saved =
          await _engagementService.isListingSaved(user.uid, listing.id);
      if (!mounted) return;
      setState(() => _saved = saved);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(saved ? 'Saved' : 'Removed from saved')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _reportListing() async {
    final listing = widget.listing;
    final user = _currentUser;
    if (listing == null) return;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to report a listing.')),
      );
      return;
    }

    await _listingService.reportListing(
      listingId: listing.id,
      userId: user.uid,
      reason: 'Potentially misleading info',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report submitted. Our team will review.')),
    );
  }

  Future<void> _setPriceAlert() async {
    final listing = widget.listing;
    final user = _currentUser;
    if (listing == null) return;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to enable price alerts.')),
      );
      return;
    }

    final alertPrice = listing.priceNgn * 0.95;
    await _engagementService.createPriceAlert(
      uid: user.uid,
      listingId: listing.id,
      targetPriceNgn: alertPrice,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Price alert set for ${CurrencyFormatter.naira(alertPrice)}',
        ),
      ),
    );
  }

  Future<void> _launchPhone() async {
    final listing = widget.listing;
    final phone = listing?.phone ?? '';
    if (phone.isEmpty) return;
    unawaited(_leadService.trackLeadEvent(
      eventType: LeadEventType.callTap,
      listingId: listing!.id,
      dealershipId: listing.dealershipId,
      userId: _currentUser?.uid,
    ));
    final uri = Uri.parse('tel:$phone');
    await launchUrl(uri);
  }

  Future<void> _launchWhatsapp() async {
    final listing = widget.listing;
    final whatsapp = listing?.whatsapp ?? '';
    if (whatsapp.isEmpty) return;
    unawaited(_leadService.trackLeadEvent(
      eventType: LeadEventType.whatsappTap,
      listingId: listing!.id,
      dealershipId: listing.dealershipId,
      userId: _currentUser?.uid,
    ));
    final clean = whatsapp.replaceAll('+', '');
    final uri = Uri.parse('https://wa.me/$clean');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _launchEmail() async {
    final listing = widget.listing;
    final email = listing?.email ?? '';
    if (email.isEmpty) return;
    unawaited(_leadService.trackLeadEvent(
      eventType: LeadEventType.emailTap,
      listingId: listing!.id,
      dealershipId: listing.dealershipId,
      userId: _currentUser?.uid,
    ));
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Inquiry about ${listing.name} ${listing.year}',
      },
    );
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    if (listing == null) {
      return Scaffold(
        backgroundColor: PremiumMinimalistColors.pureWhite,
        appBar: AppBar(
          backgroundColor: MidnightDriveColors.midnightBlue,
          title: const Text('Car details'),
        ),
        body: const SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'This listing is no longer available.',
                style: AppTextStyles.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: PremiumMinimalistColors.pureWhite,
      appBar: AppBar(
        backgroundColor: MidnightDriveColors.midnightBlue,
        title: const Text('Car details'),
        actions: [
          IconButton(
            onPressed: _saving ? null : _toggleSave,
            icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_border),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'alert') {
                _setPriceAlert();
              } else if (value == 'report') {
                _reportListing();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'alert',
                child: Text('Set price alert'),
              ),
              PopupMenuItem(
                value: 'report',
                child: Text('Report listing'),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroImage(listing),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${listing.name} ${listing.year}',
                      style: AppTextStyles.h2,
                    ).animate().fadeIn(duration: 280.ms),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyFormatter.naira(listing.priceNgn),
                      style: AppTextStyles.price.copyWith(fontSize: 28),
                    ).animate().fadeIn(delay: 50.ms, duration: 280.ms),
                    const SizedBox(height: 8),
                    Text(
                      '${listing.bodyType} | ${listing.mileageKm} km | ${listing.location}',
                      style: AppTextStyles.body,
                    ).animate().fadeIn(delay: 90.ms, duration: 280.ms),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _specChip(listing.trimLevel),
                        _specChip(listing.optionPackage),
                        _specChip('Engine: ${listing.engineHealth}'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildDealerCatalogBar(),
                    const SizedBox(height: 18),
                    const Text('Description', style: AppTextStyles.h3),
                    const SizedBox(height: 8),
                    Text(
                      listing.description.isEmpty
                          ? 'Payments are handled directly between buyer and seller. '
                              'Use verified dealer channels below before any commitment.'
                          : listing.description,
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 8),
                    if (listing.featureHighlights.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: listing.featureHighlights
                            .map(
                              (feature) => Chip(
                                label: Text(feature),
                                labelStyle: AppTextStyles.caption.copyWith(
                                  color: MidnightDriveColors.deepNavy,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 24),
                    const Text('Key specs', style: AppTextStyles.h3),
                    const SizedBox(height: 8),
                    _buildSpecs(listing),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDealerCatalogBar() {
    final listing = widget.listing;
    if (listing == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFEFF4FF),
        border: Border.all(color: const Color(0xFFD4E2FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            listing.dealershipName,
            style: AppTextStyles.bodyLarge.copyWith(
              color: MidnightDriveColors.deepNavy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Contact dealership or view their posts/catalogue from these channels.',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _launchPhone,
                icon: const Icon(Icons.call_outlined),
                label: const Text('Call'),
              ),
              OutlinedButton.icon(
                onPressed: _launchWhatsapp,
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Message'),
              ),
              OutlinedButton.icon(
                onPressed: _launchEmail,
                icon: const Icon(Icons.email_outlined),
                label: const Text('Email'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage(CarListing data) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Hero(
        tag: 'listing_${data.id}',
        child: CachedNetworkImage(
          imageUrl: data.heroImageUrl,
          fit: BoxFit.cover,
          placeholder: (context, _) => Container(
            color: PremiumMinimalistColors.lightGray,
          ),
          errorWidget: (context, _, __) => Container(
            color: PremiumMinimalistColors.lightGray,
            child: const Center(
              child: Icon(
                Icons.broken_image_outlined,
                size: 44,
                color: AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecs(CarListing data) {
    final specs = <String, String>{
      'Make': data.make,
      'Model': data.model,
      'Trim': data.trimLevel,
      'Option package': data.optionPackage,
      'Transmission': data.transmission,
      'Fuel Type': data.fuelType,
      'Drivetrain': data.drivetrain,
      'Engine health': data.engineHealth,
      'Condition grade': data.conditionGrade,
      'Body Type': data.bodyType,
      'Mileage': '${data.mileageKm} km',
    };

    return Column(
      children: specs.entries
          .map(
            (e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(e.key, style: AppTextStyles.body),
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

  Widget _specChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: MidnightDriveColors.deepNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    if (widget.listing == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: MidnightDriveColors.deepNavy,
        border: Border(top: BorderSide(color: Colors.black26)),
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
              onPressed: _toggleSave,
              child: Text(_saved ? 'Saved' : 'Save listing'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _launchWhatsapp,
              child: const Text('Contact dealer'),
            ),
          ),
        ],
      ),
    );
  }
}
