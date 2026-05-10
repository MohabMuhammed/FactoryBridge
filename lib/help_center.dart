import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'chat_screen.dart'; // تأكدي أن هذا الملف موجود ويحتوي على كود صفحة الشات

class HelpCenterScreen extends StatelessWidget {
  static const routeName = '/help-center';

  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // درجة اللون السماوي
    const Color customBackgroundSky = Color(0xFFC7D7E4);

    return Scaffold(
      backgroundColor: customBackgroundSky,
      body: SafeArea(
        child: Column(
          children: [
            // AppBar المخصص
            _buildCustomAppBar(context),

            const SizedBox(height: 10),

            // Container الأبيض الأساسي
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(35),
                    topRight: Radius.circular(35),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 25,
                  ),
                  child: Column(
                    children: [
                      _buildSearchField(),

                      const SizedBox(height: 30),

                      _buildHelpTopicCard(
                        title: "Getting started",
                        subtitle: "Learn the basics of using FactoryBridge",
                        icon: Icons.menu_book_rounded,
                        articleCount: "10 Articles",
                      ),

                      _buildHelpTopicCard(
                        title: "Account management",
                        subtitle: "Learn how to manage your account",
                        icon: Icons.person_outline_rounded,
                        articleCount: "10 Articles",
                      ),

                      const SizedBox(height: 25),
                      const Text(
                        "Contact Support",
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // كروت التواصل - هنا التعديل الأساسي
                      _buildSupportCard(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: "Live Chat",
                        subtitle: "Chat with our support team",
                        buttonText: "Start chat",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ChatScreen(),
                            ),
                          );
                        },
                      ),
                      _buildSupportCard(
                        icon: Icons.email_outlined,
                        title: "Email Support",
                        subtitle: "support@factorybridge.com",
                        buttonText: "Email us",
                        onTap: () {
                          // هنا يمكن إضافة كود فتح الإيميل لاحقاً
                          print("Opening Email...");
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 18,
                  color: Color(0xFF2D3142),
                ),
              ),
            ),
          ),
          const Text(
            "Help Center",
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3142),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const TextField(
        decoration: InputDecoration(
          hintText: "Search for help articles",
          hintStyle: TextStyle(fontFamily: 'Crimson'),
          prefixIcon: Icon(Icons.search, color: Colors.black45),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildHelpTopicCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required String articleCount,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFC7D7E4).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: const Color(0xFF2D3142)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  articleCount,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              fontFamily: 'Crimson',
              color: Color(0xFF2D3142),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
              fontFamily: 'Crimson',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Browse article >",
            style: TextStyle(
              color: AppColors.buttonBlue,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  // التعديل هنا: إضافة VoidCallback onTap
  Widget _buildSupportCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFFC7D7E4).withOpacity(0.5),
            child: Icon(icon, color: const Color(0xFF2D3142)),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              fontFamily: 'Crimson',
              color: Color(0xFF2D3142),
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
              fontFamily: 'Crimson',
            ),
          ),
          const SizedBox(height: 15),
          OutlinedButton(
            onPressed: onTap, // استخدام الـ onTap هنا
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.buttonBlue),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              minimumSize: const Size(130, 40),
            ),
            child: Text(
              buttonText,
              style: TextStyle(
                color: AppColors.buttonBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
