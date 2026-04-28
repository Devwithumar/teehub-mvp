import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../../data/models/car_listing.dart';
import '../../../data/models/saved_search.dart';
import '../../../data/services/engagement_service.dart';
import '../../widgets/listings/listing_card.dart';
import '../browse/car_detail_screen.dart';

class SavedHubScreen extends StatelessWidget {
  const SavedHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(
        child: Text('Sign in to access saved listings and alerts.'),
      );
    }

    final service = EngagementService();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Saved listings'),
              Tab(text: 'Saved searches'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                StreamBuilder<List<CarListing>>(
                  stream: service.watchSavedListings(user.uid),
                  builder: (context, snapshot) {
                    final listings = snapshot.data ?? const <CarListing>[];
                    if (listings.isEmpty) {
                      return _buildEmptyState(
                        title: 'No saved listings yet',
                        subtitle: 'Tap the bookmark icon on any listing.',
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: listings.length,
                      itemBuilder: (context, index) {
                        final listing = listings[index];
                        return SizedBox(
                          height: 280,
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
                        );
                      },
                    );
                  },
                ),
                StreamBuilder<List<SavedSearch>>(
                  stream: service.watchSavedSearches(user.uid),
                  builder: (context, snapshot) {
                    final searches = snapshot.data ?? const <SavedSearch>[];
                    if (searches.isEmpty) {
                      return _buildEmptyState(
                        title: 'No saved searches',
                        subtitle: 'Save a search in Browse to get alerts.',
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: searches.length,
                      itemBuilder: (context, index) {
                        final search = searches[index];
                        return ListTile(
                          tileColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          title: Text(
                            search.query.isEmpty ? 'Any car' : search.query,
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: PremiumMinimalistColors.zinc,
                            ),
                          ),
                          subtitle: Text(
                            [
                              if (search.bodyType != null) search.bodyType!,
                              if (search.location != null) search.location!,
                            ].join(' | '),
                          ),
                          trailing: IconButton(
                            onPressed: () => service.deleteSavedSearch(
                              uid: user.uid,
                              savedSearchId: search.id,
                            ),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bookmark_outline, size: 42, color: AppColors.muted),
            const SizedBox(height: 10),
            Text(title, style: AppTextStyles.bodyLarge),
            const SizedBox(height: 6),
            Text(subtitle, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
