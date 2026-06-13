import 'package:flutter/material.dart';
import 'signup.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';

class SelectUserScreen extends StatelessWidget {
  static const routeName = '/selectusr';

  const SelectUserScreen({super.key});

  static const Color topBoxColor = AppColors.lightBackground;
  static const Color bottomBoxColor = AppColors.primaryBlue;

  static Future<void> _navigateToSignup(BuildContext context, String userType) async {
    final store = UserProfileStore.instance;
    final profile = store.current;
    final token = store.authToken;

    if (profile != null && token != null) {
      if (profile.userType != userType) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Access Denied'),
            content: Text(
              'This account is registered as a ${profile.userType}.\nYou cannot continue as a $userType.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }
    }
    Navigator.pushNamed(context, SignupScreen.routeName, arguments: userType);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/background2.jpeg', fit: BoxFit.cover),
          ),
          SafeArea(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(240, 255, 255, 255),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowColor,
                      blurRadius: 18,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                      decoration: const BoxDecoration(
                        color: topBoxColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        children: [
                          Image.asset('assets/FactoryIcon.png', height: 80, fit: BoxFit.contain),
                          const SizedBox(height: 18),
                          const Text(
                            'Continue as a Factory',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 26,
                              fontFamily: 'Lobster',
                              fontWeight: FontWeight.w400,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: 170,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: bottomBoxColor,
                                textStyle: const TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Lobster',
                                  fontWeight: FontWeight.w400,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () => _navigateToSignup(context, 'factory'),
                              child: const Text('Continue'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                      decoration: const BoxDecoration(
                        color: bottomBoxColor,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        children: [
                          Image.asset('assets/BrandIcon.png', height: 80, fit: BoxFit.contain),
                          const SizedBox(height: 18),
                          const Text(
                            'Continue as a Brand',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 26,
                              fontFamily: 'Lobster',
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: 170,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: bottomBoxColor,
                                textStyle: const TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Lobster',
                                  fontWeight: FontWeight.w400,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () => _navigateToSignup(context, 'brand'),
                              child: const Text('Continue'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}