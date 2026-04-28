import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/car_listing.dart';
import '../../../data/models/dealership_profile.dart';
import '../../../data/services/dealership_service.dart';
import '../../../data/services/listing_service.dart';
import '../../../data/services/monetization_service.dart';
import '../../widgets/forms/country_phone_field.dart';
import 'listing_composer_screen.dart';

class DealerStudioScreen extends StatefulWidget {
  const DealerStudioScreen({super.key});

  @override
  State<DealerStudioScreen> createState() => _DealerStudioScreenState();
}

class _DealerStudioScreenState extends State<DealerStudioScreen> {
  final DealershipService _dealershipService = DealershipService();
  final ListingService _listingService = ListingService();

  User? get _user => FirebaseAuth.instance.currentUser;

  Future<void> _openListingComposer({
    required DealershipProfile dealership,
    CarListing? existing,
  }) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ListingComposerScreen(
          dealership: dealership,
          existing: existing,
        ),
      ),
    );

    if (changed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(existing == null ? 'Vehicle posted.' : 'Listing updated.'),
        ),
      );
    }
  }

  Widget _inputField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
    String? helperText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: (value) {
          if (!required) return null;
          return (value == null || value.trim().isEmpty) ? 'Required' : null;
        },
        decoration: InputDecoration(
          labelText: label,
          helperText: helperText,
        ),
      ),
    );
  }

  Future<void> _openDealerOnboarding() async {
    final user = _user;
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    final dealershipNameController = TextEditingController();
    final cityController = TextEditingController(text: 'Lagos');
    final stateController = TextEditingController(text: 'Lagos');
    final phoneController = TextEditingController();
    final whatsappController = TextEditingController();
    final emailController = TextEditingController(text: user.email ?? '');
    final websiteController = TextEditingController();
    final bioController = TextEditingController();

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Dealer onboarding'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _inputField(dealershipNameController, 'Dealership name'),
                    _inputField(cityController, 'City'),
                    _inputField(stateController, 'State'),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CountryPhoneField(
                        label: 'Phone',
                        initialValue: phoneController.text,
                        onChanged: (value) => phoneController.text = value,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CountryPhoneField(
                        label: 'WhatsApp',
                        initialValue: whatsappController.text,
                        onChanged: (value) => whatsappController.text = value,
                        required: false,
                        helperText: 'Optional',
                      ),
                    ),
                    _inputField(emailController, 'Business email'),
                    _inputField(
                      websiteController,
                      'Website or social link',
                      required: false,
                      helperText: 'Optional',
                    ),
                    _inputField(bioController, 'Business summary'),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() != true) return;
                Navigator.of(context).pop(true);
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true) return;

    final profile = DealershipProfile(
      id: user.uid,
      ownerUid: user.uid,
      name: dealershipNameController.text.trim(),
      city: cityController.text.trim(),
      state: stateController.text.trim(),
      phone: phoneController.text.trim(),
      whatsapp: whatsappController.text.trim(),
      email: emailController.text.trim(),
      website: websiteController.text.trim(),
      bio: bioController.text.trim(),
    );
    await _dealershipService.upsertDealership(profile);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Dealer profile submitted for verification')),
    );
  }

  Future<void> _requestTierUpgrade(DealershipProfile dealership) async {
    SubscriptionTier selectedTier = dealership.tier;
    final paymentRefController = TextEditingController();

    final shouldSubmit = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Request tier upgrade'),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<SubscriptionTier>(
                    initialValue: selectedTier,
                    decoration: const InputDecoration(labelText: 'Target tier'),
                    items: SubscriptionTier.values
                        .map(
                          (tier) => DropdownMenuItem(
                            value: tier,
                            child:
                                Text(MonetizationService.forTier(tier).label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() => selectedTier = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: paymentRefController,
                    decoration: const InputDecoration(
                      labelText: 'Transfer reference',
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );

    if (shouldSubmit != true) return;

    await _dealershipService.requestSubscriptionUpgrade(
      dealershipId: dealership.id,
      requestedTier: selectedTier,
      paymentReference: paymentRefController.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Upgrade request submitted.')),
    );
  }

  Future<void> _buyCredits(DealershipProfile dealership) async {
    final creditsController = TextEditingController(text: '20');
    final paymentRefController = TextEditingController();
    final shouldSubmit = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Buy listing credits'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: creditsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Credits'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: paymentRefController,
                decoration:
                    const InputDecoration(labelText: 'Transfer reference'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );

    if (shouldSubmit != true) return;
    final credits = int.tryParse(creditsController.text.trim()) ?? 0;
    if (credits <= 0) return;

    await _dealershipService.requestListingCreditPurchase(
      dealershipId: dealership.id,
      credits: credits,
      paymentReference: paymentRefController.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Credit purchase request submitted for review.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in to access Dealer Studio.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dealer Studio'),
      ),
      body: StreamBuilder<DealershipProfile?>(
        stream: _dealershipService.watchDealership(user.uid),
        builder: (context, snapshot) {
          final dealership = snapshot.data;
          if (snapshot.connectionState == ConnectionState.waiting &&
              dealership == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (dealership == null) {
            return Center(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.storefront_outlined, size: 42),
                    const SizedBox(height: 8),
                    const Text(
                      'Create your dealership profile',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Set up your dealership to start listing cars, collect leads, and manage monthly fees.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _openDealerOnboarding,
                      child: const Text('Start onboarding'),
                    ),
                  ],
                ),
              ),
            );
          }

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                _buildDealerHeader(dealership),
                const TabBar(
                  tabs: [
                    Tab(text: 'Inventory'),
                    Tab(text: 'Billing'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildInventoryTab(dealership),
                      _buildBillingTab(dealership),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: StreamBuilder<DealershipProfile?>(
        stream: _dealershipService.watchDealership(user.uid),
        builder: (context, snapshot) {
          final dealership = snapshot.data;
          if (dealership == null) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => _openListingComposer(dealership: dealership),
            icon: const Icon(Icons.add),
            label: const Text('Post vehicle'),
          );
        },
      ),
    );
  }

  Widget _buildDealerHeader(DealershipProfile dealership) {
    final verificationText = switch (dealership.verificationStatus) {
      DealershipVerificationStatus.verified => 'Verified',
      DealershipVerificationStatus.pending => 'Verification pending',
      DealershipVerificationStatus.rejected => 'Verification rejected',
    };

    final verificationColor = switch (dealership.verificationStatus) {
      DealershipVerificationStatus.verified =>
        PremiumMinimalistColors.forestGreen,
      DealershipVerificationStatus.pending => PremiumMinimalistColors.amber,
      DealershipVerificationStatus.rejected => Colors.redAccent,
    };

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: MidnightDriveColors.deepNavy,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dealership.name,
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            dealership.locationLabel,
            style: AppTextStyles.caption.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: verificationColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              verificationText,
              style: AppTextStyles.caption.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryTab(DealershipProfile dealership) {
    return StreamBuilder<List<CarListing>>(
      stream: _listingService.watchDealershipListings(dealership.id),
      builder: (context, snapshot) {
        final listings = snapshot.data ?? const <CarListing>[];
        if (listings.isEmpty) {
          return const Center(
            child: Text(
              'No listings yet. Add your first inventory item.',
              style: AppTextStyles.body,
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: listings.length,
          itemBuilder: (context, index) {
            final listing = listings[index];
            return ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              title: Text('${listing.name} ${listing.year}'),
              subtitle: Text(
                '${CurrencyFormatter.naira(listing.priceNgn)} | ${listing.location} | ${listing.trimLevel}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _openListingComposer(
                        dealership: dealership, existing: listing),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    onPressed: () => _listingService.deleteListing(listing.id),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBillingTab(DealershipProfile dealership) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  'Current tier: ${MonetizationService.forTier(dealership.tier).label}'),
              const SizedBox(height: 6),
              Text('Listing credits: ${dealership.listingCredits}'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MonetizationService.tiers
                    .map(
                      (tier) => Container(
                        width: 220,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F6FC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tier.label, style: AppTextStyles.bodyLarge),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyFormatter.naira(tier.monthlyFeeNgn),
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${tier.includedListings} active listings',
                              style: AppTextStyles.caption,
                            ),
                            Text(
                              '${tier.includedCredits} lead credits',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              const Text(
                'Dealer payments are processed outside the app and confirmed manually with transfer references.',
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _requestTierUpgrade(dealership),
                      child: const Text('Request tier upgrade'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _buyCredits(dealership),
                      child: const Text('Request credits'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
