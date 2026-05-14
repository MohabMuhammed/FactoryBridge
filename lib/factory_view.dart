import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'favorites_manager.dart';
import 'models/factory_listing_model.dart';
import 'chat_conversation_screen.dart';
import 'api/chat_api.dart';
import 'api/factory_api.dart';
import 'api/review_api.dart';
import 'profile_data_store.dart';
import 'api/sample_request_api.dart';




class FactoryViewScreen extends StatefulWidget {
  static const routeName = '/factory-view';
  final FactoryListingModel factory;

  const FactoryViewScreen({super.key, required this.factory});

  @override
  State<FactoryViewScreen> createState() => _FactoryViewScreenState();
}

class _FactoryViewScreenState extends State<FactoryViewScreen> {
  int _activeTab = 0;
  FactoryDetailModel? _details;
  List<ReviewModel> _reviews = [];
  bool _isLoadingReviews = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await FavoritesManager.instance.loadFavorites();

    try {
      final token = UserProfileStore.instance.authToken;
      final details = await FactoryApi.fetchFactoryDetails(
        widget.factory.id,
        token,
      );
      if (mounted) {
        setState(() {
          _details = details;
        });
      }
    } catch (e) {
      print('Error loading details: $e');
    }

    try {
      final token = UserProfileStore.instance.authToken;
      final reviews = await FactoryApi.fetchFactoryReviews(
        widget.factory.id,
        token,
      );
      if (mounted) {
        setState(() {
          _reviews = reviews;
          _isLoadingReviews = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingReviews = false);
      }
    }
  }

  // ✅ Request Sample Dialog
  Future<void> _showRequestSampleDialog() async {
    final productController = TextEditingController();
    final notesController = TextEditingController();
    int quantity = 100;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Request Sample',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: productController,
                decoration: InputDecoration(
                  hintText: 'Product name',
                  hintStyle: const TextStyle(fontFamily: 'Crimson'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.primaryBlue),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Quantity: ',
                    style: TextStyle(fontFamily: 'Crimson', fontSize: 15)),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => setModalState(() {
                      if (quantity > 1) quantity -= 10;
                    }),
                  ),
                  Text('$quantity',
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => setModalState(() => quantity += 10),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Additional notes (optional)',
                  hintStyle: const TextStyle(fontFamily: 'Crimson'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.primaryBlue),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (productController.text.trim().isEmpty) return;
                    try {
                      final token = UserProfileStore.instance.authToken ?? '';
                      await SampleRequestApi.createRequest(
                        factoryId: widget.factory.id,
                        productName: productController.text.trim(),
                        quantity: quantity,
                        notes: notesController.text.trim(),
                        token: token,
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Sample request sent successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to send request')),
                      );
                    }
                  },
                  child: const Text('Send Request',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ Add Review Dialog
  Future<void> _showAddReviewDialog() async {
    double rating = 5;
    final commentController = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Review',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              // Stars
              Row(
                children: List.generate(
                  5,
                  (i) => IconButton(
                    icon: Icon(
                      i < rating ? Icons.star : Icons.star_border,
                      color: const Color(0xFFFFC107),
                      size: 32,
                    ),
                    onPressed: () => setModalState(() => rating = (i + 1).toDouble()),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Comment
              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Write your review...',
                  hintStyle: const TextStyle(fontFamily: 'Crimson'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.primaryBlue),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (commentController.text.trim().isEmpty) return;
                    try {
                      final token = UserProfileStore.instance.authToken ?? '';
                      final userName =
                          UserProfileStore.instance.userName ?? 'Anonymous';
                      await ReviewApi.submitReview(
                        factoryId: widget.factory.id,
                        rating: rating,
                        comment: commentController.text.trim(),
                        userName: userName,
                        token: token,
                      );
                      Navigator.pop(context);
                      await _loadData();
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Failed to submit review')),
                      );
                    }
                  },
                  child: const Text(
                    'Submit',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> get _capabilities {
    if (_details != null) {
      return _details!.capabilities;
    }
    final caps = <String>{};
    if (widget.factory.productCategories.isNotEmpty) {
      caps.add(widget.factory.productCategories);
    }
    caps.add('Quality Control');
    caps.add('Export Ready');
    if (widget.factory.productionCapacity.isNotEmpty) {
      caps.add('Bulk Orders');
    }
    return caps.toList();
  }

  List<String> get _certifications {
    if (_details != null) {
      return _details!.certifications;
    }
    if (widget.factory.certifications.isNotEmpty) {
      return [widget.factory.certifications];
    }
    return ['Verification pending'];
  }

  @override
  Widget build(BuildContext context) {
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
          child: (_details?.imageUrl.isNotEmpty ?? false)
              ? _details!.imageUrl.startsWith('http')
                  ? Image.network(_details!.imageUrl, fit: BoxFit.cover)
                  : Image.asset(_details!.imageUrl, fit: BoxFit.cover)
              : widget.factory.imageUrl.isEmpty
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
                _details?.name ?? widget.factory.factoryName,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _details?.description ?? widget.factory.description,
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
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          (_details?.rating ?? widget.factory.rating)
                              .toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.star,
                            size: 14, color: Color(0xFFFFC107)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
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
                final myId = UserProfileStore.instance.userId ?? '';
                final conversation = ChatApi.startConversationLocally(
                  myId: myId,
                  otherId: widget.factory.id,
                  otherName: _details?.name ?? widget.factory.factoryName,
                  otherImageUrl:
                      _details?.imageUrl ?? widget.factory.imageUrl,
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
              onPressed: _showRequestSampleDialog,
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
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
          children: [
            _buildTabItem('Details', 0),
            _buildTabItem('Reviews', 1),
          ],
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
            _details?.description ?? widget.factory.description,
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
            children: _capabilities
                .map((cap) => _buildTag(cap, _getIconForCapability(cap)))
                .toList(),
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
          _buildDetailRow(
            Icons.location_on,
            'Location',
            _details?.location ?? widget.factory.location,
          ),
          const SizedBox(height: 10),
          _buildDetailRow(
            Icons.shield,
            'Certifications',
            _certifications.isNotEmpty
                ? _certifications.join(', ')
                : 'Verification pending',
          ),
          const SizedBox(height: 10),
          _buildDetailRow(
            Icons.check_circle,
            'Verification',
            _details?.verificationStatus ??
                'Verified supplier on FactoryBridge',
          ),
          if (widget.factory.productionCapacity.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildDetailRow(
              Icons.inventory_2,
              'Production Capacity',
              widget.factory.productionCapacity,
            ),
          ],
          if (widget.factory.machinery.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildDetailRow(
              Icons.construction,
              'Machinery',
              widget.factory.machinery,
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  IconData _getIconForCapability(String capability) {
    final lower = capability.toLowerCase();
    if (lower.contains('production') || lower.contains('manufacturing')) {
      return Icons.factory;
    } else if (lower.contains('quality')) {
      return Icons.verified;
    } else if (lower.contains('export')) {
      return Icons.public;
    } else if (lower.contains('bulk') || lower.contains('order')) {
      return Icons.inventory;
    }
    return Icons.check_circle;
  }

  // ✅ Reviews Tab مع زر Add Review
  Widget _buildReviewsTab() {
    if (_isLoadingReviews) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    return Column(
      children: [
        // ✅ زر Add Review
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              elevation: 0,
            ),
            onPressed: _showAddReviewDialog,
            icon: const Icon(Icons.rate_review, color: Colors.white),
            label: const Text(
              'Add Review',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Reviews list
        if (_reviews.isEmpty)
          const Expanded(
            child: Center(
              child: Text(
                'No reviews yet',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: _reviews.length,
              itemBuilder: (context, index) {
                final review = _reviews[index];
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
                            review.userName,
                            style: const TextStyle(
                              fontFamily: 'Crimson',
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            review.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontFamily: 'Crimson',
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.star,
                              color: Color(0xFFFFC107), size: 16),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        review.comment,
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
              },
            ),
          ),
      ],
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