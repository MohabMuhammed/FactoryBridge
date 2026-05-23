import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'user_profile_form.dart';

class ProfileDetails extends StatefulWidget {
  static const routeName = '/profile-details';

  const ProfileDetails({super.key});

  @override
  State<ProfileDetails> createState() => _ProfileDetailsState();
}

class _ProfileDetailsState extends State<ProfileDetails> {
  @override
  Widget build(BuildContext context) {
    final profile = UserProfileStore.instance.current;

    return Scaffold(
      body: SafeArea(
        child: Container(
          color: AppColors.lightBackground,
          child: profile == null
              ? _buildEmptyState(context)
              : SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBackButton(context),
                      const SizedBox(height: 18),
                      _buildHeader(profile, context),
                      const SizedBox(height: 16),
                      Center(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 12,
                            ),
                          ),
                          onPressed: () async {
                            await Navigator.pushNamed(
                              context,
                              UserProfileForm.routeName,
                              arguments: profile.userType,
                            );
                            if (mounted) setState(() {});
                          },
                          child: const Text(
                            'Edit Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildInfoSection(profile),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 12),
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.iconBlue.withValues(alpha: 0.35),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.arrow_back_ios_new,
            size: 16,
            color: AppColors.iconBlue,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(UserProfileData profile, BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.iconBlue, width: 2),
                    color: AppColors.iconBlue.withValues(alpha: 0.15),
                  ),
                  child: ClipOval(
                    child: profile.profileImageUrl != null &&
                            profile.profileImageUrl!.isNotEmpty
                        ? Image.network(
                            profile.profileImageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.person,
                              size: 48,
                              color: AppColors.iconBlue,
                            ),
                          )
                        : const Icon(
                            Icons.person,
                            size: 48,
                            color: AppColors.iconBlue,
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        UserProfileForm.routeName,
                        arguments: profile.userType,
                      );
                      if (mounted) setState(() {});
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              profile.displayName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.iconBlue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              profile.userType == 'brand' ? 'Brand Account' : 'Factory Account',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.iconBlue.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(UserProfileData profile) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
        child: Column(
          children: [
            _buildField('Email', profile.email),
            const SizedBox(height: 12),
            _buildField('Description', profile.description),
            const SizedBox(height: 12),
            _buildField('Location', profile.location),
            const SizedBox(height: 12),
            _buildField('Product Categories', profile.productCategories),
            const SizedBox(height: 12),
            if (profile.userType == 'brand') ...[
              _buildField('Industry', profile.industry),
              const SizedBox(height: 12),
              _buildField('Contact Information', profile.contactInfo),
            ] else ...[
              _buildField('Production Capacity', profile.productionCapacity),
              const SizedBox(height: 12),
              _buildField('Certifications', profile.certifications),
              const SizedBox(height: 12),
              _buildField('Machinery', profile.machinery),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, String? value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value?.trim().isNotEmpty == true ? value! : 'Not provided',
            style: TextStyle(
              color: AppColors.iconBlue.withValues(alpha: 0.9),
              fontSize: 16,
              fontFamily: 'Crimson',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'No profile data available yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  UserProfileForm.routeName,
                  arguments:
                      UserProfileStore.instance.current?.userType ?? 'brand',
                );
              },
              child: const Text(
                'Complete Profile',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
