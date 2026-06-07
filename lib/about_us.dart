import 'package:flutter/material.dart';
import 'constants/colors.dart';

class AboutFactoryBridgePage extends StatelessWidget {
  const AboutFactoryBridgePage({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryBlue;
    final lightBg = AppColors.lightBackground;

    return Scaffold(
      backgroundColor: lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // HEADER
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.navyBlue.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                          color: AppColors.navyBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      children: [
                        Icon(Icons.factory, color: primary, size: 30),
                        const SizedBox(width: 8),
                        Text(
                          "FactoryBridge",
                          style: TextStyle(
                            color: primary,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // HERO
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ABOUT US",
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        color: primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Connecting\nBrands with\nManufacturers\nWorldwide",
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 34,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "FactoryBridge is a transparent, efficient,\nand secure B2B platform that connects\nbrands with verified manufacturers\nacross the globe.",
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        color: AppColors.secondaryText,
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // STATS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.grey.shade200, blurRadius: 10),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: const [
                      StatItem("2500+", "Active Factories", Icons.factory),
                      StatItem("25000+", "Active Brands", Icons.store),
                      StatItem("20+", "Countries", Icons.public),
                      StatItem("200000+", "Orders", Icons.shopping_cart),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // MISSION + VISION
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    InfoCard(
                      icon: Icons.gps_fixed,
                      title: "Our Mission",
                      desc:
                          "To democratize global manufacturing by connecting brands with trusted factories, making production accessible to businesses of all sizes.",
                    ),
                    const SizedBox(height: 16),
                    InfoCard(
                      icon: Icons.remove_red_eye,
                      title: "Our Vision",
                      desc:
                          "A world where any brand can bring their product ideas to life through transparent, efficient, and sustainable manufacturing partnerships.",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // WHY
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Text(
                      "WHY FACTORYBRIDGE?",
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Built for Smarter Manufacturing",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: const [
                    FeatureItem(Icons.verified_user, "Verified Partners"),
                    FeatureItem(Icons.search, "Smart Matching"),
                    FeatureItem(Icons.chat_bubble, "Seamless Communication"),
                    FeatureItem(Icons.trending_up, "Scalable Growth"),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // STORY
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: primary,
                            child: const Icon(
                              Icons.menu_book,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            "Our Story",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Founded in 2023, FactoryBridge was born from a simple observation: finding the right manufacturing partner shouldn’t be complicated, expensive, or risky.\n\nWe’ve built a platform that brings transparency to global manufacturing, enabling brands of all sizes to connect with verified factories, compare quotes, and manage production seamlessly.\n\nToday, we’re proud to serve thousands of brands and factories across 20+ countries.",
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.8,
                          color: Colors.grey.shade800,
                        ),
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
}

// STAT ITEM
class StatItem extends StatelessWidget {
  final String number;
  final String label;
  final IconData icon;

  const StatItem(this.number, this.label, this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.iconBlue),
        const SizedBox(height: 8),
        Text(
          number,
          style: const TextStyle(
            color: AppColors.primaryBlue,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(label, textAlign: TextAlign.center),
      ],
    );
  }
}

// INFO CARD
class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 8)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.accentBeige,
            child: Icon(icon, color: AppColors.primaryBlue),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  desc,
                  style: TextStyle(color: Colors.grey.shade700, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// FEATURE ITEM
class FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const FeatureItem(this.icon, this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.accentBeige,
            child: Icon(icon, color: AppColors.primaryBlue),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
