import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'constants/colors.dart';
import 'chat_screen.dart';
import 'api/api_config.dart';
import 'profile_data_store.dart';

// ⬇️ New: link with local articles
import 'help_data.dart' as help_data;
import 'articles_list_screen.dart';
import 'services/safe_state_mixin.dart';

// ── Model ──
class HelpCategory {
  final String title;
  final String subtitle;
  final String iconName;
  final int articleCount;

  HelpCategory({
    required this.title,
    required this.subtitle,
    required this.iconName,
    required this.articleCount,
  });

  factory HelpCategory.fromJson(Map<String, dynamic> json) {
    return HelpCategory(
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      iconName: json['iconName'] ?? 'help',
      articleCount: json['articleCount'] ?? 0,
    );
  }
}

class HelpCenterScreen extends StatefulWidget {
  static const routeName = '/help-center';
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> with SafeStateMixin {
  final TextEditingController _searchController = TextEditingController();

  List<HelpCategory> _categories = [];
  List<HelpCategory> _searchResults = [];
  bool _isLoadingCategories = true;
  bool _isSearching = false;
  bool _isLoadingSearch = false;
  bool _isSendingEmail = false;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Get userId from JWT ──
  Future<String?> _getUserId() async {
    final token = UserProfileStore.instance.authToken;
    if (token == null || token.isEmpty) return null;

    final parts = token.split('.');
    if (parts.length != 3) return null;

    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final map = jsonDecode(payload);
    return map['userId'];
  }

  // ── Fetch Categories ──
  Future<void> _fetchCategories() async {
    try {
      final response = await http
          .get(apiUri('help/categories'))
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        safeSetState(() {
          _categories = data.map((e) => HelpCategory.fromJson(e)).toList();
          _isLoadingCategories = false;
        });
      } else {
        safeSetState(() => _isLoadingCategories = false);
      }
    } catch (e) {
      if (!mounted) return;
      safeSetState(() => _isLoadingCategories = false);
    }
  }

  // ── Search ──
  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      safeSetState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }

    safeSetState(() {
      _isSearching = true;
      _isLoadingSearch = true;
    });

    try {
      final uri = apiUri(
        'help/search',
      ).replace(queryParameters: {'q': query.trim()});

      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        safeSetState(() {
          _searchResults = data.map((e) => HelpCategory.fromJson(e)).toList();
          _isLoadingSearch = false;
        });
      } else {
        safeSetState(() => _isLoadingSearch = false);
      }
    } catch (e) {
      if (!mounted) return;
      safeSetState(() => _isLoadingSearch = false);
    }
  }

  // ── 🆕 Open articles for the category ──
  void _openArticles(String categoryTitle) {
    // Find the category in local articles by title
    help_data.HelpCategory? matching;
    for (final cat in help_data.kHelpCategories) {
      if (cat.title.toLowerCase().trim() ==
          categoryTitle.toLowerCase().trim()) {
        matching = cat;
        break;
      }
    }

    if (matching == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Articles coming soon for this category.',
            style: TextStyle(fontFamily: 'Crimson'),
          ),
          backgroundColor: Colors.black87,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ArticlesListScreen(category: matching!),
      ),
    );
  }

  // ── Email Support ──
  Future<void> _sendEmailSupport() async {
    final emailController = TextEditingController();
    final subjectController = TextEditingController();
    final messageController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Email Support',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D3142),
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogField(
                emailController,
                'Your Email',
                Icons.email_outlined,
              ),
              const SizedBox(height: 12),
              _buildDialogField(
                subjectController,
                'Subject',
                Icons.subject_rounded,
              ),
              const SizedBox(height: 12),
              _buildDialogField(
                messageController,
                'Message',
                Icons.message_outlined,
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              if (emailController.text.isEmpty ||
                  subjectController.text.isEmpty ||
                  messageController.text.isEmpty) {
                return;
              }

              Navigator.pop(ctx);
              safeSetState(() => _isSendingEmail = true);

              try {
                final response = await http
                    .post(
                      apiUri('help/email-support'),
                      headers: {'Content-Type': 'application/json'},
                      body: jsonEncode({
                        'userEmail': emailController.text.trim(),
                        'subject': subjectController.text.trim(),
                        'message': messageController.text.trim(),
                      }),
                    )
                    .timeout(const Duration(seconds: 15));

                if (!mounted) return;
                safeSetState(() => _isSendingEmail = false);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      response.statusCode == 200
                          ? '✅ Email sent successfully!'
                          : '❌ Failed to send. Please try again.',
                      style: const TextStyle(fontFamily: 'Crimson'),
                    ),
                    backgroundColor: response.statusCode == 200
                        ? Colors.green
                        : Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                safeSetState(() => _isSendingEmail = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Connection error. Please try again.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'Send',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontFamily: 'Crimson'),
        prefixIcon: Icon(icon, color: AppColors.primaryBlue, size: 20),
        filled: true,
        fillColor: const Color(0xFFF2F2F2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ── Icon mapper ──
  IconData _mapIcon(String iconName) {
    switch (iconName) {
      case 'menu_book':
        return Icons.menu_book_rounded;
      case 'person':
        return Icons.person_outline_rounded;
      case 'payment':
        return Icons.payment_outlined;
      case 'settings':
        return Icons.settings_outlined;
      case 'shipping':
        return Icons.local_shipping_outlined;
      default:
        return Icons.help_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyBlue,
      body: SafeArea(
        child: Column(
          children: [
            _buildCustomAppBar(context),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.lightBackground,
                  borderRadius: const BorderRadius.only(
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Search ──
                      _buildSearchField(),
                      const SizedBox(height: 24),

                      // ── Search Results or Categories ──
                      if (_isSearching) ...[
                        if (_isLoadingSearch)
                          const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryBlue,
                            ),
                          )
                        else if (_searchResults.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                'No results found.\nTry a different keyword.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Crimson',
                                  fontSize: 15,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          )
                        else
                          ..._searchResults.map(
                            (cat) => _buildHelpTopicCard(
                              title: cat.title,
                              subtitle: cat.subtitle,
                              icon: _mapIcon(cat.iconName),
                              articleCount: '${cat.articleCount} Articles',
                            ),
                          ),
                      ] else ...[
                        if (_isLoadingCategories)
                          const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryBlue,
                            ),
                          )
                        else if (_categories.isEmpty) ...[
                          // Fallback if the backend doesn't respond — using titles from kHelpCategories
                          _buildHelpTopicCard(
                            title: 'Getting started',
                            subtitle: 'Learn the basics of using FactoryBridge',
                            icon: Icons.menu_book_rounded,
                            articleCount: '4 Articles',
                          ),
                          _buildHelpTopicCard(
                            title: 'Account management',
                            subtitle: 'Learn how to manage your account',
                            icon: Icons.person_outline_rounded,
                            articleCount: '4 Articles',
                          ),
                          _buildHelpTopicCard(
                            title: 'Orders & Production',
                            subtitle:
                                'Everything about placing and tracking orders',
                            icon: Icons.inventory_2_outlined,
                            articleCount: '4 Articles',
                          ),
                          _buildHelpTopicCard(
                            title: 'Payments & Billing',
                            subtitle: 'Payments, invoices, and refunds',
                            icon: Icons.payment_outlined,
                            articleCount: '3 Articles',
                          ),
                        ] else
                          ..._categories.map(
                            (cat) => _buildHelpTopicCard(
                              title: cat.title,
                              subtitle: cat.subtitle,
                              icon: _mapIcon(cat.iconName),
                              articleCount: '${cat.articleCount} Articles',
                            ),
                          ),
                      ],

                      const SizedBox(height: 10),
                      const Text(
                        'Contact Support',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Live Chat ──
                      _buildSupportCard(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Live Chat',
                        subtitle: 'Chat with our support team',
                        buttonText: 'Start chat',
                        onTap: () async {
                          final userId = await _getUserId();
                          if (!mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(userId: userId ?? ''),
                            ),
                          );
                        },
                      ),

                      // ── Email Support ──
                      _buildSupportCard(
                        icon: Icons.email_outlined,
                        title: 'Email Support',
                        subtitle: 'support@factorybridge.com',
                        buttonText: _isSendingEmail ? 'Sending...' : 'Email us',
                        onTap: _isSendingEmail ? () {} : _sendEmailSupport,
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      color: AppColors.navyBlue,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.accentBeige,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 18,
                  color: AppColors.navyBlue,
                ),
              ),
            ),
          ),
          const Text(
            'Help Center',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.accentBeige,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.borderGray),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search for help articles',
          hintStyle: const TextStyle(
            fontFamily: 'Crimson',
            color: AppColors.secondaryText,
          ),
          prefixIcon: const Icon(Icons.search, color: AppColors.primaryBlue),
          suffixIcon: _isSearching
              ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    safeSetState(() {
                      _isSearching = false;
                      _searchResults = [];
                    });
                  },
                  child: const Icon(
                    Icons.close,
                    color: AppColors.secondaryText,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
        onChanged: _performSearch,
      ),
    );
  }

  Widget _buildHelpTopicCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required String articleCount,
  }) {
    // ⬇️ New: wrap the entire card with a GestureDetector to make it tappable
    return GestureDetector(
      onTap: () => _openArticles(title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderGray),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowColor,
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
                    color: AppColors.accentBeige.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppColors.primaryBlue),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    articleCount,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondaryText,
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
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
                fontFamily: 'Crimson',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Browse article >',
              style: const TextStyle(
                color: AppColors.buttonBlue,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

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
        border: Border.all(color: AppColors.borderGray),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: AppColors.accentBeige.withOpacity(0.5),
            child: Icon(icon, color: AppColors.primaryBlue),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              fontFamily: 'Crimson',
              color: AppColors.primaryBlue,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 14,
              fontFamily: 'Crimson',
            ),
          ),
          const SizedBox(height: 15),
          OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.primaryBlue),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              minimumSize: const Size(130, 40),
            ),
            child: Text(
              buttonText,
              style: const TextStyle(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}