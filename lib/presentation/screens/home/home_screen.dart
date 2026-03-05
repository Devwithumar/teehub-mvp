import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';
import '../browse/browse_screen.dart';
import '../browse/car_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
        return 'Compare';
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
        duration: const Duration(milliseconds: 220),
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
        return _buildPlaceholderTab(
          icon: Icons.compare_arrows,
          title: 'Compare cars',
          description: 'Save two or more listings to compare them side by side.',
        );
      case MainTab.saved:
        return _buildPlaceholderTab(
          icon: Icons.favorite,
          title: 'Saved listings',
          description: 'Shortlist cars you like so you can revisit them quickly.',
        );
      case MainTab.profile:
        return _buildPlaceholderTab(
          icon: Icons.person,
          title: 'Your profile',
          description: 'Manage account details, activity, and notifications.',
        );
    }
  }

  Widget _buildPlaceholderTab({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: MidnightDriveColors.deepNavy,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textLight, size: 40),
            const SizedBox(height: 14),
            Text(
              title,
              style: AppTextStyles.h3.copyWith(color: AppColors.textLight),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textLight.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _currentTab = MainTab.browse),
              child: const Text('Explore inventory'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Find your next ride',
              style: AppTextStyles.h1.copyWith(
                color: AppColors.textLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Search, filter, and shortlist listings in a few taps.',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textLight.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 20),
            _buildSearchBar(),
            const SizedBox(height: 22),
            _buildVehicleTypeSelector(),
            const SizedBox(height: 22),
            _buildFeaturedCatalog(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: MidnightDriveColors.deepNavy,
        borderRadius: BorderRadius.circular(16),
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
                hintText: 'Search model, year, location',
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

  Widget _buildFeaturedCatalog() {
    final featured = kDemoListings.take(5).toList();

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
        SizedBox(
          height: 235,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: featured.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final listing = featured[index];
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CarDetailScreen(listing: listing),
                    ),
                  );
                },
                child: Container(
                  width: 260,
                  decoration: BoxDecoration(
                    color: AppColors.cardLight,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: PremiumMinimalistColors.lightGray,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.directions_car,
                              size: 48,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${listing.name} ${listing.year}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: PremiumMinimalistColors.zinc,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${listing.price.toStringAsFixed(0)}',
                        style: AppTextStyles.price,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${listing.bodyType} | ${listing.location}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
