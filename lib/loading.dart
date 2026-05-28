import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'selectusr.dart';
import 'brand_home.dart';
import 'factory_home.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'api/user_profile_api.dart';
import 'services/socket_service.dart';

class LoadingScreen extends StatefulWidget {
  static const routeName = '/loading';

  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) _checkSessionAndNavigate();
    });
  }

  // ✅ Check the saved session
  Future<void> _checkSessionAndNavigate() async {
    final userType = await UserProfileStore.instance.loadSession();

    if (!mounted) return;

    if (userType != null) {
      final token = UserProfileStore.instance.authToken;
      if (token != null && token.isNotEmpty) {
        try {
          final backendProfile = await UserProfileApi.fetchProfile(
            userType,
            token,
          );
          if (backendProfile != null) {
            backendProfile.email =
                UserProfileStore.instance.current?.email ??
                backendProfile.email;
            backendProfile.username =
                UserProfileStore.instance.current?.username ??
                backendProfile.username;
            UserProfileStore.instance.current = backendProfile;
            await UserProfileStore.instance.saveSession();
          }
        } catch (error) {
          // Invalid or expired session token, force re-login so user data stays consistent.
          await UserProfileStore.instance.clearSession();
          if (!mounted) return;
          Navigator.pushReplacementNamed(context, SelectUserScreen.routeName);
          return;
        }
      }
    }

    if (userType == 'brand') {
      if (!mounted) return;
      SocketService.instance.init();
      Navigator.pushReplacementNamed(context, BrandHomeScreen.routeName);
    } else if (userType == 'factory') {
      if (!mounted) return;
      SocketService.instance.init();
      Navigator.pushReplacementNamed(context, FactoryHomeScreen.routeName);
    } else {
      // No saved session → navigate to the selection screen
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, SelectUserScreen.routeName);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/SilksBackground.jpg', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.50,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.80),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.40),
                        blurRadius: 10,
                        spreadRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Stack(
                children: [
                  Center(
                    child: Transform.translate(
                      offset: const Offset(0, -100),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            'FactoryBridge',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 45,
                              fontFamily: 'Lobster',
                              fontWeight: FontWeight.w400,
                              color: AppColors.lightBackground,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Bridging Factories to Fashion',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 21,
                              fontFamily: 'Lobster',
                              fontWeight: FontWeight.w400,
                              color: AppColors.lightBackground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 60,
                    child: Center(
                      child: RotationTransition(
                        turns: _controller,
                        child: SizedBox(
                          width: 80,
                          height: 80,
                          child: SvgPicture.asset(
                            'assets/Loading Circle.svg',
                            fit: BoxFit.contain,
                            placeholderBuilder: (BuildContext context) =>
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.lightBackground,
                                      width: 4,
                                    ),
                                  ),
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
