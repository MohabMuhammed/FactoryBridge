import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'selectusr.dart';
import 'constants/colors.dart';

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
      if (mounted) {
        Navigator.pushReplacementNamed(context, SelectUserScreen.routeName);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2F4157),
              Color(0xFF3A516C),
              Color(0xFF3E5673),
              Color(0xFF425B7A),
              Color(0xFF496587),
              Color(0xFF5B7DA8),
              Color(0xFF668DBD),
            ],
            stops: [0.0, 0.2067, 0.274, 0.3413, 0.4712, 0.7933, 1.0],
          ),
        ),
        child: SafeArea(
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
                            color: AppColors.lightBlue,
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
                            color: AppColors.softCream,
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
                          'Loading Circle.svg',
                          fit: BoxFit.contain,
                          placeholderBuilder: (BuildContext context) =>
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.lightBlue,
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
      ),
    );
  }
}
