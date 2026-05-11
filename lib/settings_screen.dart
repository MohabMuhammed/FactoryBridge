import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'profile_details.dart';
import 'help_center.dart';
import 'privacy_security_screen.dart';
import 'notifications_screen.dart';
import 'favorites_screen.dart';
// ─────────────────────────────────────────────────────────────────────────────
// PROFILE SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class SettingsScreen extends StatelessWidget {
  static const routeName = '/settings';

  const SettingsScreen({super.key});

  // ── TODO: replace with real user data from backend / auth provider ──
  static const String _fallbackUserName = 'Talia Ahmed';
  static const String? _fallbackProfileImageUrl =
      null; // set to network URL when ready

  @override
  Widget build(BuildContext context) {
    final profile = UserProfileStore.instance.current;
    final userName = profile?.displayName ?? _fallbackUserName;
    final profileImageUrl =
        profile?.profileImageUrl ?? _fallbackProfileImageUrl;

    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/SilksBackground.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Back button ──
              Padding(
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
              ),
              const SizedBox(height: 20),

              // ── Profile avatar + name ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.iconBlue,
                                width: 2,
                              ),
                              color: AppColors.iconBlue.withValues(alpha: 0.15),
                            ),
                            child: ClipOval(
                              child: profileImageUrl != null
                                  ? Image.network(
                                      profileImageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                                Icons.person,
                                                size: 40,
                                              ),
                                    )
                                  : const Icon(
                                      Icons.person,
                                      size: 40,
                                      color: AppColors.iconBlue,
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () {
                                // TODO: open image picker to change profile photo
                              },
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 14,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        userName,
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                          color: AppColors.iconBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 36),

              // ── First box: Profile, Notification, Privacy & Security, Favorites ──
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildMenuItemInBox(
                        context,
                        label: 'Profile',
                        iconPath: 'assets/ProfileIcon.png',
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            ProfileDetails.routeName,
                          );
                        },
                        topPadding: 20,
                      ),
                      _buildMenuItemInBox(
                        context,
                        label: 'Notification',
                        iconPath: 'assets/NotificationIcon.png',
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            NotificationsScreen.routeName,
                          );
                        },
                      ),
                      _buildMenuItemInBox(
                        context,
                        label: 'Privacy & Security',
                        iconPath: 'assets/SecurityIcon.png',
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            PrivacySecurityScreen.routeName,
                          );
                        },
                        isLast: profile?.userType == 'factory',
                      ),
                      if (profile?.userType != 'factory')
                        _buildMenuItemInBox(
                          context,
                          label: 'Favorites',
                          iconPath: 'assets/FavoriteIcon.png',
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              FavoritesScreen.routeName,
                            );
                          },
                          isLast: true,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Second box: About Us, Help & Support, Logout ──
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildMenuItemInBox(
                        context,
                        label: 'About Us',
                        iconPath: 'assets/AboutIcon.png',
                        onTap: () {
                          // TODO: navigate to about us screen
                        },
                        topPadding: 20,
                      ),
                      _buildMenuItemInBox(
                        context,
                        label: 'Help & Support',
                        iconPath: 'assets/HelpIcon.png',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HelpCenterScreen(),
                            ),
                          );
                        },
                      ),
                      _buildMenuItemInBox(
                        context,
                        label: 'Logout',
                        iconPath: 'assets/LogoutIcon.png',
                        onTap: () {
                          _showLogoutDialog(context);
                        },
                        isLast: true,
                        isLogout: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // WIDGETS
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildMenuItemInBox(
    BuildContext context, {
    required String label,
    required String iconPath,
    required VoidCallback onTap,
    bool isLast = false,
    bool isLogout = false,
    double topPadding = 14,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: 18,
              right: 18,
              top: topPadding,
              bottom: 14,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Icon on the left
                Image.asset(iconPath, width: 24, height: 24),
                const SizedBox(width: 12),
                // Label in the center
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: isLogout
                          ? Color.fromARGB(221, 198, 42, 45)
                          : AppColors.iconBlue,
                    ),
                  ),
                ),
                // Arrow on the right
                Icon(
                  Icons.arrow_forward_ios,
                  size: 19,
                  color: isLogout
                      ? Color.fromARGB(221, 198, 42, 45)
                      : AppColors.iconBlue,
                ),
              ],
            ),
          ),
          if (!isLast)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Divider(
                color: AppColors.iconBlue.withValues(alpha: 0.35),
                thickness: 1,
              ),
            ),
        ],
      ),
    );
  }

  /// Logout confirmation dialog
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Logout',
          style: TextStyle(fontFamily: 'Lobster', color: AppColors.primaryBlue),
        ),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(fontFamily: 'Crimson', fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.labelGray),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: clear auth token/session and navigate to selectusr
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/selectusr',
                (route) => false,
              );
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.white, fontFamily: 'Crimson'),
            ),
          ),
        ],
      ),
    );
  }
}
