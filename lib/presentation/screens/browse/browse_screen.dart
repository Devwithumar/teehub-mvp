import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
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
  late final TextEditingController _searchController;
  late String _searchQuery;
  String? _selectedBodyType;
  ListingSortOption _sortOption = ListingSortOption.recommended;

  List<String> get _bodyTypes => kDemoListings
      .map((listing) => listing.bodyType)
      .toSet()
      .toList()
    ..sort();

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedBodyType != null ||
      _sortOption != ListingSortOption.recommended;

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
    });
    _notifyFiltersChanged();
  }

  List<DummyListing> _filteredListings() {
    final filtered = kDemoListings.where((listing) {
      final matchesQuery = _searchQuery.isEmpty ||
          listing.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          listing.location.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          listing.year.toString().contains(_searchQuery);
      final matchesBodyType =
          _selectedBodyType == null || listing.bodyType == _selectedBodyType;
      return matchesQuery && matchesBodyType;
    }).toList();

    switch (_sortOption) {
      case ListingSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case ListingSortOption.priceHighToLow:
        filtered.sort((a, b) => b.price.compareTo(a.price));
      case ListingSortOption.mileageLowToHigh:
        filtered.sort((a, b) => a.mileage.compareTo(b.mileage));
      case ListingSortOption.newestYear:
        filtered.sort((a, b) => b.year.compareTo(a.year));
      case ListingSortOption.recommended:
        filtered.sort((a, b) {
          if (a.isVerified == b.isVerified) {
            return b.year.compareTo(a.year);
          }
          return a.isVerified ? -1 : 1;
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
    if (width >= 1200) return 4;
    if (width >= 800) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final listings = _filteredListings();

    final content = Container(
      color: PremiumMinimalistColors.lightGray,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchField(),
            const SizedBox(height: 12),
            _buildBodyTypeFilters(),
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
                      border: Border.all(color: PremiumMinimalistColors.lightGray),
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
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount:
                                _crossAxisCountForWidth(constraints.maxWidth),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          itemCount: listings.length,
                          itemBuilder: (context, index) {
                            final listing = listings[index];
                            return _CarCard(listing: listing);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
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
        hintText: 'Search by model, year, or location',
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

  Widget _buildBodyTypeFilters() {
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
          ..._bodyTypes.map(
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

class DummyListing {
  final String id;
  final String name;
  final int year;
  final double price;
  final int mileage;
  final String location;
  final double distanceKm;
  final String bodyType;
  final String fuelType;
  final bool isVerified;

  const DummyListing({
    required this.id,
    required this.name,
    required this.year,
    required this.price,
    required this.mileage,
    required this.location,
    required this.distanceKm,
    required this.bodyType,
    required this.fuelType,
    this.isVerified = true,
  });
}

const List<DummyListing> kDemoListings = [
  DummyListing(
    id: 'car_001',
    name: 'Tesla Model S',
    year: 2024,
    price: 82000,
    mileage: 12000,
    location: 'Abuja, NG',
    distanceKm: 4.1,
    bodyType: 'Sedan',
    fuelType: 'Electric',
  ),
  DummyListing(
    id: 'car_002',
    name: 'Toyota Land Cruiser',
    year: 2023,
    price: 76000,
    mileage: 18000,
    location: 'Lagos, NG',
    distanceKm: 6.8,
    bodyType: 'SUV',
    fuelType: 'Petrol',
  ),
  DummyListing(
    id: 'car_003',
    name: 'Mercedes C300',
    year: 2022,
    price: 47000,
    mileage: 28000,
    location: 'Port Harcourt, NG',
    distanceKm: 9.3,
    bodyType: 'Sedan',
    fuelType: 'Petrol',
  ),
  DummyListing(
    id: 'car_004',
    name: 'Ford Ranger Wildtrak',
    year: 2023,
    price: 51000,
    mileage: 21000,
    location: 'Kano, NG',
    distanceKm: 11.2,
    bodyType: 'Truck',
    fuelType: 'Diesel',
  ),
  DummyListing(
    id: 'car_005',
    name: 'Porsche 911 Carrera',
    year: 2021,
    price: 98000,
    mileage: 15000,
    location: 'Lagos, NG',
    distanceKm: 3.6,
    bodyType: 'Coupe',
    fuelType: 'Petrol',
  ),
  DummyListing(
    id: 'car_006',
    name: 'Lexus RX 350',
    year: 2022,
    price: 54000,
    mileage: 26000,
    location: 'Ibadan, NG',
    distanceKm: 12.4,
    bodyType: 'SUV',
    fuelType: 'Petrol',
  ),
  DummyListing(
    id: 'car_007',
    name: 'Volkswagen Golf GTI',
    year: 2020,
    price: 32000,
    mileage: 41000,
    location: 'Enugu, NG',
    distanceKm: 17.5,
    bodyType: 'Hatchback',
    fuelType: 'Petrol',
    isVerified: false,
  ),
  DummyListing(
    id: 'car_008',
    name: 'BMW 430i Convertible',
    year: 2023,
    price: 69000,
    mileage: 16000,
    location: 'Asaba, NG',
    distanceKm: 8.2,
    bodyType: 'Convertible',
    fuelType: 'Petrol',
  ),
];

class _CarCard extends StatelessWidget {
  final DummyListing listing;

  const _CarCard({required this.listing});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CarDetailScreen(listing: listing),
          ),
        );
      },
      child: Card(
        color: PremiumMinimalistColors.pureWhite,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Container(
                  color: PremiumMinimalistColors.lightGray,
                  child: const Center(
                    child: Icon(
                      Icons.directions_car,
                      size: 40,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${listing.name} ${listing.year}',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: PremiumMinimalistColors.zinc,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${listing.price.toStringAsFixed(0)}',
                    style: AppTextStyles.price.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${listing.bodyType} | ${listing.mileage} km',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    listing.location,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
