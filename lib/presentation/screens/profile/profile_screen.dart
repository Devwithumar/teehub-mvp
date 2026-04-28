import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/models/user_role.dart';
import '../../../data/services/firebase_auth_service.dart';
import '../../../data/services/user_profile_service.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onSignedOut;
  final VoidCallback? onOpenDealerStudio;

  const ProfileScreen({
    super.key,
    this.onSignedOut,
    this.onOpenDealerStudio,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = FirebaseAuthService();
  final _profileService = UserProfileService();
  bool _isSaving = false;

  Future<void> _openEditDialog(UserProfile profile) async {
    final nameController = TextEditingController(text: profile.name);
    final locationController = TextEditingController(text: profile.location);

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true) return;
    if (!mounted) return;

    setState(() => _isSaving = true);
    try {
      await _profileService.upsertProfile(
        uid: profile.uid,
        email: profile.email,
        name: nameController.text.trim(),
        location: locationController.text.trim(),
        role: profile.role,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleSignOut() async {
    await _authService.signOut();
    if (!mounted) return;
    widget.onSignedOut?.call();
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    if (user == null) {
      return const Center(child: Text('No active user session'));
    }

    return StreamBuilder<UserProfile?>(
      stream: _profileService.watchProfile(user.uid),
      builder: (context, snapshot) {
        final profile = snapshot.data;

        if (snapshot.connectionState == ConnectionState.waiting &&
            profile == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final resolvedProfile = profile ??
            UserProfile(
              uid: user.uid,
              name: user.displayName ?? 'TeeHub User',
              email: user.email ?? '',
              location: 'Nigeria',
              role: UserRole.buyer,
              createdAt: user.metadata.creationTime,
            );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHero(resolvedProfile, user)
                  .animate()
                  .fadeIn(duration: 280.ms)
                  .slideY(begin: 0.06, end: 0),
              const SizedBox(height: 14),
              _buildAtGlance(resolvedProfile, user)
                  .animate(delay: 40.ms)
                  .fadeIn(duration: 280.ms),
              const SizedBox(height: 14),
              _buildProfileDetails(resolvedProfile)
                  .animate(delay: 80.ms)
                  .fadeIn(duration: 280.ms),
              const SizedBox(height: 14),
              _buildActionSection(resolvedProfile)
                  .animate(delay: 120.ms)
                  .fadeIn(duration: 280.ms),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHero(UserProfile profile, User user) {
    final initial = profile.name.isEmpty ? 'T' : profile.name[0].toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            MidnightDriveColors.deepNavy,
            MidnightDriveColors.midnightBlue,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                child: Text(
                  initial,
                  style: AppTextStyles.h3.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textLight.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _metaChip(
                icon: Icons.verified_outlined,
                text: 'Verified account',
              ),
              _metaChip(
                icon: Icons.pin_drop_outlined,
                text: profile.location,
              ),
              _metaChip(
                icon: Icons.badge_outlined,
                text: profile.role == UserRole.dealer ? 'Dealer' : 'Buyer',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaChip({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildAtGlance(UserProfile profile, User user) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            title: 'Account type',
            value: profile.role == UserRole.dealer ? 'Dealer' : 'Buyer',
            icon: Icons.business_center_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            title: 'Member since',
            value: _formatMonthYear(
                profile.createdAt ?? user.metadata.creationTime),
            icon: Icons.calendar_month_outlined,
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x11223A5E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: MidnightDriveColors.primaryBlue, size: 20),
          const SizedBox(height: 8),
          Text(title, style: AppTextStyles.caption),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: PremiumMinimalistColors.zinc,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetails(UserProfile profile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x11223A5E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile details',
            style:
                AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _detailRow(Icons.person_outline, 'Full name', profile.name),
          const SizedBox(height: 10),
          _detailRow(Icons.alternate_email_outlined, 'Email', profile.email),
          const SizedBox(height: 10),
          _detailRow(Icons.location_on_outlined, 'Location', profile.location),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: const Color(0x0F0047FF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: MidnightDriveColors.primaryBlue),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: PremiumMinimalistColors.slateGray,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isEmpty ? '-' : value,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: PremiumMinimalistColors.zinc,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionSection(UserProfile profile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x11223A5E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Actions',
            style:
                AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (widget.onOpenDealerStudio != null) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.onOpenDealerStudio,
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('Open Dealer Studio'),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isSaving ? null : () => _openEditDialog(profile),
              icon: _isSaving
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.edit_outlined),
              label: Text(_isSaving ? 'Saving...' : 'Edit profile'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _handleSignOut,
              icon: const Icon(Icons.logout),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F2744),
              ),
              label: const Text('Sign out'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatMonthYear(DateTime? value) {
    if (value == null) return 'Unknown';
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[value.month - 1]} ${value.year}';
  }
}
