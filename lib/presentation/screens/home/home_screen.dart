import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/car_listing.dart';
import '../../../data/services/listing_service.dart';
import '../../../routes/app_router.dart';
import '../../widgets/listings/listing_card.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';
import '../browse/browse_screen.dart';
import '../browse/car_detail_screen.dart';
import '../dealer/dealer_studio_screen.dart';
import '../profile/profile_screen.dart';
import '../repairs/repair_centers_screen.dart';
import '../saved/saved_hub_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ListingService _listingService = ListingService();
  MainTab _currentTab = MainTab.home;
  final TextEditingController _homeSearchController = TextEditingController();
  String _browseSearchQuery = '';
  String? _browseBodyType;
  String? _selectedQuickBodyType;

  static const List<String> _quickTypes = [
    'Sedan',
    'SUV',
    'Coupe',
    'Truck',
    'Hatchback',
    'Convertible',
  ];

  static const List<_MarketInsight> _insights = [
    _MarketInsight(
      title: 'Lagos demand pulse',
      detail: 'SUV and crossover leads are growing faster this quarter.',
    ),
    _MarketInsight(
      title: 'Abuja premium lane',
      detail: 'Verified dealer inventory converts better for luxury sedans.',
    ),
    _MarketInsight(
      title: 'Port Harcourt value picks',
      detail: 'Lower-mileage used trucks are currently under-supplied.',
    ),
  ];

  @override
  void dispose() {
    _homeSearchController.dispose();
    super.dispose();
  }

  String get _currentTabTitle {
    switch (_currentTab) {
      case MainTab.home:
        return 'TeeHub Autos';
      case MainTab.browse:
        return 'Browse inventory';
      case MainTab.compare:
        return 'Nearby repairs';
      case MainTab.saved:
        return 'Saved';
      case MainTab.profile:
        return 'Profile';
    }
  }

  void _openBrowseFromHome({String? query, String? bodyType}) {
    setState(() {
      _browseSearchQuery = (query ?? _homeSearchController.text).trim();
      _browseBodyType = bodyType;
      _currentTab = MainTab.browse;
    });
  }

  void _handleSignedOut() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.splash,
      (route) => false,
    );
  }

  void _openDealerStudio() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DealerStudioScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MidnightDriveColors.midnightBlue,
      appBar: AppBar(
        title: Text(_currentTabTitle),
        backgroundColor: MidnightDriveColors.midnightBlue,
      ),
      bottomNavigationBar: TeeHubBottomNavBar(
        currentTab: _currentTab,
        onTabSelected: (tab) {
          setState(() => _currentTab = tab);
        },
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        child: KeyedSubtree(
          key: ValueKey<MainTab>(_currentTab),
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentTab) {
      case MainTab.home:
        return _buildHomeContent();
      case MainTab.browse:
        return BrowseScreen(
          showScaffold: false,
          initialSearchQuery: _browseSearchQuery,
          initialBodyType: _browseBodyType,
          onFiltersChanged: (query, bodyType) {
            _browseSearchQuery = query;
            _browseBodyType = bodyType;
          },
        );
      case MainTab.compare:
        return const RepairCentersScreen();
      case MainTab.saved:
        return const SavedHubScreen();
      case MainTab.profile:
        return ProfileScreen(
          onSignedOut: _handleSignedOut,
          onOpenDealerStudio: _openDealerStudio,
        );
    }
  }

  Widget _buildHomeContent() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            MidnightDriveColors.midnightBlue,
            MidnightDriveColors.deepNavy,
          ],
        ),
      ),
      child: SafeArea(
        child: StreamBuilder<List<CarListing>>(
          stream: _listingService.watchPublishedListings(),
          builder: (context, snapshot) {
            final listings = snapshot.data ?? const <CarListing>[];
            final featured = listings.where((l) => l.isFeatured).take(6).toList();
            final fallbackFeatured = listings.take(6).toList();
            final displayListings = featured.isEmpty ? fallbackFeatured : featured;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroBanner()
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.06, end: 0),
                  const SizedBox(height: 18),
                  _buildSearchBar()
                      .animate(delay: 60.ms)
                      .fadeIn(duration: 280.ms)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 20),
                  _buildVehicleTypeSelector().animate(delay: 110.ms).fadeIn(),
                  const SizedBox(height: 22),
                  _buildFeaturedCatalog(displayListings)
                      .animate(delay: 140.ms)
                      .fadeIn(),
                  const SizedBox(height: 22),
                  _buildGrowthSection().animate(delay: 160.ms).fadeIn(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF102D53), Color(0xFF0D1E33)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nigeria\'s trusted car marketplace',
            style: AppTextStyles.h2.copyWith(
              color: AppColors.textLight,
              height: 1.22,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Dealer onboarding, live inventory, verified listings, and repair discovery.',
            style: AppTextStyles.body.copyWith(
              color: AppColors.textLight.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: _openDealerStudio,
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('Open Dealer Studio'),
              ),
              OutlinedButton.icon(
                onPressed: () => _openBrowseFromHome(),
                icon: const Icon(Icons.search),
                label: const Text('Browse listings'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: MidnightDriveColors.deepNavy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _homeSearchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => _openBrowseFromHome(query: value),
              style: AppTextStyles.body.copyWith(color: Colors.white),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Search model, year, city, dealership',
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.textLight.withValues(alpha: 0.7),
                ),
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            onPressed: () => _openBrowseFromHome(),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleTypeSelector() {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _quickTypes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final type = _quickTypes[index];
          final isSelected = _selectedQuickBodyType == type;
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() => _selectedQuickBodyType = type);
              _openBrowseFromHome(bodyType: type);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? MidnightDriveColors.primaryBlue
                    : MidnightDriveColors.deepNavy,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? MidnightDriveColors.mintGreen
                      : Colors.transparent,
                ),
              ),
              child: Center(
                child: Text(
                  type,
                  style: AppTextStyles.body.copyWith(color: Colors.white),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedCatalog(List<CarListing> featured) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Featured cars',
              style: AppTextStyles.h2.copyWith(color: AppColors.textLight),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => _openBrowseFromHome(),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (featured.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MidnightDriveColors.deepNavy,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'No featured listings yet.',
              style: AppTextStyles.body.copyWith(color: Colors.white),
            ),
          )
        else
          SizedBox(
            height: 290,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: featured.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final listing = featured[index];
                return SizedBox(
                  width: 280,
                  child: ListingCard(
                    listing: listing,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CarDetailScreen(listing: listing),
                        ),
                      );
                    },
                  ),
                ).animate(delay: (index * 50).ms).fadeIn(duration: 280.ms);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildGrowthSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Growth insights',
          style: AppTextStyles.h2.copyWith(color: AppColors.textLight),
        ),
        const SizedBox(height: 10),
        ..._insights.map(
          (insight) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MidnightDriveColors.deepNavy,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight.detail,
                  style: AppTextStyles.caption.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Dealer fees start from ${CurrencyFormatter.naira(150000)} monthly.',
                  style: AppTextStyles.body.copyWith(
                    color: MidnightDriveColors.deepNavy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: _openDealerStudio,
                child: const Text('Monetize now'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MarketInsight {
  final String title;
  final String detail;

  const _MarketInsight({
    required this.title,
    required this.detail,
  });
}
