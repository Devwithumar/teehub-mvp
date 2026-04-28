import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../../data/models/car_listing.dart';
import '../../../data/models/saved_search.dart';
import '../../../data/services/analytics_service.dart';
import '../../../data/services/engagement_service.dart';
import '../../../data/services/listing_service.dart';
import '../../widgets/listings/listing_card.dart';
import 'car_detail_screen.dart';

typedef BrowseFiltersChanged = void Function(String query, String? bodyType);

class BrowseScreen extends StatefulWidget {
  final bool showScaffold;
  final String initialSearchQuery;
  final String? initialBodyType;
  final BrowseFiltersChanged? onFiltersChanged;

  const BrowseScreen({
    super.key,
    this.showScaffold = true,
    this.initialSearchQuery = '',
    this.initialBodyType,
    this.onFiltersChanged,
  });

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

enum ListingSortOption {
  recommended,
  priceLowToHigh,
  priceHighToLow,
  mileageLowToHigh,
  newestYear,
}

class _BrowseScreenState extends State<BrowseScreen> {
  final ListingService _listingService = ListingService();
  final EngagementService _engagementService = EngagementService();
  final AnalyticsService _analyticsService = AnalyticsService();

  late final TextEditingController _searchController;
  late String _searchQuery;
  String? _selectedBodyType;
  ListingSortOption _sortOption = ListingSortOption.recommended;
  RangeValues _priceRange = const RangeValues(0, 200000000);

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedBodyType != null ||
      _sortOption != ListingSortOption.recommended ||
      _priceRange.start > 0 ||
      _priceRange.end < 200000000;

  User? get _currentUser => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialSearchQuery.trim();
    _selectedBodyType = widget.initialBodyType;
    _searchController = TextEditingController(text: _searchQuery);
  }

  @override
  void didUpdateWidget(covariant BrowseScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSearchQuery.trim() != oldWidget.initialSearchQuery.trim()) {
      _searchQuery = widget.initialSearchQuery.trim();
      _searchController.value = TextEditingValue(
        text: _searchQuery,
        selection: TextSelection.collapsed(offset: _searchQuery.length),
      );
    }
    if (widget.initialBodyType != oldWidget.initialBodyType) {
      _selectedBodyType = widget.initialBodyType;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _notifyFiltersChanged() {
    widget.onFiltersChanged?.call(_searchQuery, _selectedBodyType);
  }

  void _clearAllFilters() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
      _selectedBodyType = null;
      _sortOption = ListingSortOption.recommended;
      _priceRange = const RangeValues(0, 200000000);
    });
    _notifyFiltersChanged();
  }

  List<CarListing> _filteredListings(List<CarListing> source) {
    final filtered = source.where((listing) {
      final search = _searchQuery.toLowerCase();
      final matchesQuery = _searchQuery.isEmpty ||
          listing.name.toLowerCase().contains(search) ||
          listing.location.toLowerCase().contains(search) ||
          listing.year.toString().contains(search) ||
          listing.dealershipName.toLowerCase().contains(search) ||
          listing.make.toLowerCase().contains(search) ||
          listing.model.toLowerCase().contains(search) ||
          listing.trimLevel.toLowerCase().contains(search) ||
          listing.optionPackage.toLowerCase().contains(search);

      final matchesBodyType =
          _selectedBodyType == null || listing.bodyType == _selectedBodyType;

      final matchesPrice = listing.priceNgn >= _priceRange.start &&
          listing.priceNgn <= _priceRange.end;

      return matchesQuery && matchesBodyType && matchesPrice;
    }).toList();

    switch (_sortOption) {
      case ListingSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.priceNgn.compareTo(b.priceNgn));
      case ListingSortOption.priceHighToLow:
        filtered.sort((a, b) => b.priceNgn.compareTo(a.priceNgn));
      case ListingSortOption.mileageLowToHigh:
        filtered.sort((a, b) => a.mileageKm.compareTo(b.mileageKm));
      case ListingSortOption.newestYear:
        filtered.sort((a, b) => b.year.compareTo(a.year));
      case ListingSortOption.recommended:
        filtered.sort((a, b) {
          final featureCompare =
              (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0);
          if (featureCompare != 0) return featureCompare;
          final trustCompare =
              b.verificationLevel.index.compareTo(a.verificationLevel.index);
          if (trustCompare != 0) return trustCompare;
          final confidenceCompare = b.priceConfidence.compareTo(a.priceConfidence);
          if (confidenceCompare != 0) return confidenceCompare;
          return b.year.compareTo(a.year);
        });
    }

    return filtered;
  }

  String _sortLabel(ListingSortOption option) {
    switch (option) {
      case ListingSortOption.recommended:
        return 'Recommended';
      case ListingSortOption.priceLowToHigh:
        return 'Price: low to high';
      case ListingSortOption.priceHighToLow:
        return 'Price: high to low';
      case ListingSortOption.mileageLowToHigh:
        return 'Mileage: low to high';
      case ListingSortOption.newestYear:
        return 'Newest year';
    }
  }

  int _crossAxisCountForWidth(double width) {
    if (width >= 1320) return 4;
    if (width >= 900) return 3;
    if (width >= 620) return 2;
    return 1;
  }

  Future<void> _saveCurrentSearch() async {
    final user = _currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to save searches.')),
      );
      return;
    }

    await _engagementService.saveSearch(
      SavedSearch(
        id: '',
        userId: user.uid,
        query: _searchQuery,
        bodyType: _selectedBodyType,
        minPriceNgn: _priceRange.start,
        maxPriceNgn: _priceRange.end,
      ),
    );
    await _analyticsService.logMarketplaceEvent(
      'saved_search_created',
      userId: user.uid,
      parameters: {
        'query': _searchQuery,
        'bodyType': _selectedBodyType,
      },
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Search saved. You will receive alerts.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFEAF2FF),
            PremiumMinimalistColors.lightGray,
          ],
        ),
      ),
      child: StreamBuilder<List<CarListing>>(
        stream: _listingService.watchPublishedListings(),
        builder: (context, snapshot) {
          final allListings = snapshot.data ?? const <CarListing>[];
          final listings = _filteredListings(allListings);
          final bodyTypes = allListings
              .map((listing) => listing.bodyType)
              .toSet()
              .toList()
            ..sort();

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchField(),
                const SizedBox(height: 12),
                _buildBodyTypeFilters(bodyTypes),
                const SizedBox(height: 10),
                _buildPriceFilter(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${listings.length} listing${listings.length == 1 ? '' : 's'}',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: PremiumMinimalistColors.zinc,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Save this search',
                      onPressed: _saveCurrentSearch,
                      icon: const Icon(Icons.bookmark_add_outlined),
                    ),
                    PopupMenuButton<ListingSortOption>(
                      initialValue: _sortOption,
                      onSelected: (value) {
                        setState(() => _sortOption = value);
                      },
                      itemBuilder: (context) => ListingSortOption.values
                          .map(
                            (option) => PopupMenuItem<ListingSortOption>(
                              value: option,
                              child: Text(_sortLabel(option)),
                            ),
                          )
                          .toList(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.swap_vert, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              _sortLabel(_sortOption),
                              style: AppTextStyles.caption.copyWith(
                                color: PremiumMinimalistColors.zinc,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (_hasActiveFilters)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _clearAllFilters,
                      child: const Text('Clear filters'),
                    ),
                  ),
                const SizedBox(height: 4),
                Expanded(
                  child: listings.isEmpty
                      ? _buildEmptyState()
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            return GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    _crossAxisCountForWidth(constraints.maxWidth),
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: constraints.maxWidth < 620
                                    ? 1.42
                                    : constraints.maxWidth < 900
                                        ? 0.74
                                        : 0.72,
                              ),
                              itemCount: listings.length,
                              itemBuilder: (context, index) {
                                final listing = listings[index];
                                return ListingCard(
                                  listing: listing,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => CarDetailScreen(
                                          listing: listing,
                                        ),
                                      ),
                                    );
                                  },
                                )
                                    .animate(delay: (index * 45).ms)
                                    .fadeIn(duration: 300.ms)
                                    .slideY(begin: 0.06, end: 0);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (widget.showScaffold) {
      return Scaffold(
        backgroundColor: PremiumMinimalistColors.lightGray,
        appBar: AppBar(
          title: const Text('Browse cars'),
          backgroundColor: MidnightDriveColors.deepNavy,
        ),
        body: content,
      );
    }

    return content;
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() => _searchQuery = value.trim());
        _notifyFiltersChanged();
      },
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search by model, year, dealer, make, or location',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                  });
                  _notifyFiltersChanged();
                },
                icon: const Icon(Icons.close),
              ),
      ),
    );
  }

  Widget _buildBodyTypeFilters(List<String> bodyTypes) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: _selectedBodyType == null,
              onSelected: (_) {
                setState(() => _selectedBodyType = null);
                _notifyFiltersChanged();
              },
            ),
          ),
          ...bodyTypes.map(
            (bodyType) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(bodyType),
                selected: _selectedBodyType == bodyType,
                onSelected: (_) {
                  setState(() => _selectedBodyType = bodyType);
                  _notifyFiltersChanged();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price range',
            style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700),
          ),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 200000000,
            divisions: 40,
            labels: RangeLabels(
              'N${(_priceRange.start / 1000000).toStringAsFixed(0)}m',
              'N${(_priceRange.end / 1000000).toStringAsFixed(0)}m',
            ),
            onChanged: (value) {
              setState(() => _priceRange = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off,
              size: 44,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            Text(
              'No listings match your filters',
              style: AppTextStyles.bodyLarge.copyWith(
                color: PremiumMinimalistColors.zinc,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try another search term or clear filters.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _clearAllFilters,
              child: const Text('Reset filters'),
            ),
          ],
        ),
      ),
    );
  }
}
