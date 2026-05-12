import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'favorites_manager.dart';
import 'models/factory_listing_model.dart';
import 'chat_conversation_screen.dart';
import 'models/chat_models.dart';
// import 'api/factory_api.dart';
// import 'profile_data_store.dart';

// ─────────────────────────────────────────────────────────────────────────────
// FACTORY VIEW SCREEN — Separate page for factory details
// ─────────────────────────────────────────────────────────────────────────────

class FactoryViewScreen extends StatefulWidget {
  static const routeName = '/factory-view';
  final FactoryListingModel factory;

  const FactoryViewScreen({super.key, required this.factory});

  @override
  State<FactoryViewScreen> createState() => _FactoryViewScreenState();
}

class _FactoryViewScreenState extends State<FactoryViewScreen> {
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    FavoritesManager.instance.loadFavorites().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  // TODO: Uncomment when database is ready
  // bool _isLoading = true;
  // String? _errorMessage;
  // FactoryDetailModel? _factoryDetails;
  // List<ReviewModel> _reviews = [];

  final List<Map<String, dynamic>> _reviews = [
    {
      'name': 'Lina F.',
      'rating': 4.8,
      'comment':
          'Great production quality and fast replies. Delivery was on time and communication was really smooth.',
    },
    {
      'name': 'Mia C.',
      'rating': 4.6,
      'comment':
          'Very trustworthy supplier with good attention to detail. The materials matched our sample perfectly.',
    },
    {
      'name': 'Sara H.',
      'rating': 4.9,
      'comment':
          'Excellent service, professional team and really helpful through the whole order process.',
    },
  ];

  // @override
  // void initState() {
  //   super.initState();
  //   _loadFactoryData();
  // }

  // TODO: Uncomment and use this when database is ready
  // Future<void> _loadFactoryData() async {
  //   setState(() {
  //     _isLoading = true;
  //     _errorMessage = null;
  //   });

  //   try {
  //     final token = UserProfileStore.instance.authToken;
  //     final results = await Future.wait([
  //       FactoryApi.fetchFactoryDetails(widget.factory.id, token),
  //       FactoryApi.fetchFactoryReviews(widget.factory.id, token),
  //     ]);

  //     setState(() {
  //       _factoryDetails = results[0] as FactoryDetailModel?;
  //       _reviews = results[1] as List<ReviewModel>;
  //       _isLoading = false;
  //     });
  //   } catch (e) {
  //     setState(() {
  //       _errorMessage = 'Failed to load factory data: $e';
  //       _isLoading = false;
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    // TODO: Uncomment loading/error handling when database is ready
    // if (_isLoading) {
    //   return Scaffold(
    //     backgroundColor: AppColors.lightBackground,
    //     body: const Center(child: CircularProgressIndicator()),
    //   );
    // }

    // if (_errorMessage != null) {
    //   return Scaffold(
    //     backgroundColor: AppColors.lightBackground,
    //     body: Center(
    //       child: Column(
    //         mainAxisAlignment: MainAxisAlignment.center,
    //         children: [
    //           Text(
    //             _errorMessage!,
    //             style: const TextStyle(color: Colors.red),
    //             textAlign: TextAlign.center,
    //           ),
    //           const SizedBox(height: 16),
    //           ElevatedButton(
    //             onPressed: _loadFactoryData,
    //             child: const Text('Retry'),
    //           ),
    //         ],
    //       ),
    //     ),
    //   );
    // }

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildCover(context),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildActionRow(),
                    const SizedBox(height: 20),
                    _buildTabSwitcher(),
                    const SizedBox(height: 16),
                    Expanded(child: _buildTabContent()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCover(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: 260,
          width: double.infinity,
          child: widget.factory.imageUrl.isEmpty
              ? Container(color: AppColors.primaryBlue)
              : widget.factory.imageUrl.startsWith('http')
              ? Image.network(widget.factory.imageUrl, fit: BoxFit.cover)
              : Image.asset(widget.factory.imageUrl, fit: BoxFit.cover),
        ),
        Container(
          height: 260,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.24),
                Colors.black.withValues(alpha: 0.04),
              ],
            ),
          ),
        ),
        Positioned(
          top: 16,
          left: 16,
          child: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withValues(alpha: 0.92),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.factory.factoryName,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.factory.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.factory.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.star,
                          size: 14,
                          color: Color(0xFFFFC107),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Verified Supplier',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontFamily: 'Crimson',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: Icons.chat_bubble,
              label: 'Contact',
              color: AppColors.primaryBlue,
              onPressed: () {
                // Create or find conversation with this factory
                final conversation = ChatConversationModel(
                  id: 'chat_${widget.factory.id}', // Mock ID - in real app, get from backend
                  participantName: widget.factory.factoryName,
                  title: 'Chat with ${widget.factory.factoryName}',
                  lastMessage: '',
                  lastUpdated: DateTime.now(),
                  unreadCount: 0,
                  participantImageUrl: widget.factory.imageUrl,
                );
                Navigator.pushNamed(
                  context,
                  ChatConversationScreen.routeName,
                  arguments: conversation,
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              icon: Icons.inventory_2,
              label: 'Request sample',
              color: AppColors.buttonBlue,
              onPressed: () {},
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: IconButton(
              icon: Icon(
                FavoritesManager.instance.isFavorite(widget.factory.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: Colors.black87,
              ),
              onPressed: () async {
                await FavoritesManager.instance.toggleFavorite(widget.factory);
                setState(() {});
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(vertical: 14),
        elevation: 0,
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.lightBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.borderGray.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [_buildTabItem('Details', 0), _buildTabItem('Reviews', 1)],
        ),
      ),
    );
  }

  Widget _buildTabItem(String label, int index) {
    final isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = index),
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: isActive ? Colors.black87 : AppColors.labelGray,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: _activeTab == 0 ? _buildDetailsTab() : _buildReviewsTab(),
    );
  }

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About factory',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.factory.description,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontSize: 14,
              height: 1.6,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Capabilities',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildTag('Production', Icons.factory),
              _buildTag('Quality Control', Icons.verified),
              _buildTag('Export Ready', Icons.public),
              _buildTag('Bulk Orders', Icons.inventory),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Factory details',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow(Icons.location_on, 'Location', 'Roma, Italy'),
          const SizedBox(height: 10),
          _buildDetailRow(
            Icons.shield,
            'Certifications',
            'ISO 9001, BSCI, GRS compliant',
          ),
          const SizedBox(height: 10),
          _buildDetailRow(
            Icons.check_circle,
            'Verification',
            'Verified supplier on FactoryBridge',
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return SingleChildScrollView(
      child: Column(
        children: _reviews.map((review) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightBackground,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.borderGray.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      review['name'] as String,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          (review['rating'] as double).toStringAsFixed(1),
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.star,
                          color: Color(0xFFFFC107),
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  review['comment'] as String,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 13,
                    height: 1.6,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTag(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryBlue),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontSize: 13,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.primaryBlue, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
