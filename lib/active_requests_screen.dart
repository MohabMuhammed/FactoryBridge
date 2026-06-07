import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'api/notifications_api.dart';
import 'profile_data_store.dart';
import 'api/order_api.dart';

class _IncomingRequest {
  final String? brandName;
  final String? brandLogo;
  final String? brandDescription;
  final String? brandLocation;
  final String? brandCategory;
  final String? brandIndustry;
  final String? brandContact;
  final String notificationId;
  final String requestId;
  final String productName;
  final int quantity;
  final String? selectedSize;
  final String? selectedColor;
  final String? notes;
  final DateTime createdAt;
  final bool isOrder;

  _IncomingRequest({
    required this.notificationId,
    required this.requestId,
    required this.productName,
    required this.quantity,
    this.selectedSize,
    this.selectedColor,
    this.notes,
    this.brandName,
    this.brandLogo,
    this.brandDescription,
    this.brandLocation,
    this.brandCategory,
    this.brandIndustry,
    this.brandContact,
    required this.createdAt,
    this.isOrder = false,
  });

  static _IncomingRequest? fromNotification(NotificationModel n) {
    final isOrder =
        n.title == 'New Order Received!' ||
        n.title == 'Order Details Received!';
    final requestId =
        n.data?['requestId']?.toString() ?? n.data?['orderId']?.toString();
    final productName = n.data?['productName'] as String?;
    if (requestId == null || productName == null) return null;
    final qty = n.data?['quantity'];
    String? selectedSize;
    String? selectedColor;
    if (isOrder) {
      selectedSize = n.data?['selectedSize']?.toString();
      selectedColor = n.data?['selectedColor']?.toString();
    } else {
      final productOption = n.data?['productOption'];
      if (productOption is Map<String, dynamic>) {
        selectedSize = productOption['selectedSize']?.toString();
        selectedColor = productOption['selectedColor']?.toString();
      }
    }
    final req = _IncomingRequest(
      notificationId: n.id,
      requestId: requestId,
      productName: productName,
      brandName:
          n.data?['brandName'] as String? ??
          n.data?['factoryName'] as String? ??
          n.data?['businessName'] as String? ??
          n.brandName,
      brandLogo: n.data?['brandLogo'] as String?,
      brandDescription: n.data?['brandDescription'] as String?,
      brandLocation: n.data?['brandLocation'] as String?,
      brandCategory: n.data?['brandCategory'] as String?,
      brandIndustry: n.data?['brandIndustry'] as String?,
      brandContact: n.data?['brandContact'] as String?,
      quantity: qty is int ? qty : int.tryParse(qty?.toString() ?? '') ?? 0,
      selectedSize: selectedSize,
      selectedColor: selectedColor,
      notes: n.data?['notes'] as String?,
      createdAt: n.createdAt,
      isOrder: isOrder,
    );
    return req;
  }
}

class IncomingRequestsScreen extends StatefulWidget {
  static const routeName = '/incoming-requests';
  final String? highlightRequestId;

  const IncomingRequestsScreen({super.key, this.highlightRequestId});

  @override
  State<IncomingRequestsScreen> createState() => _IncomingRequestsScreenState();
}

class _IncomingRequestsScreenState extends State<IncomingRequestsScreen> {
  List<_IncomingRequest> _requests = [];
  bool _isLoading = true;
  String? _error;
  String? _highlightedRequestId;

  static const _navy = Color(0xFF1C2B4A);
  static const _gold = Color(0xFFC8A97E);
  static const _goldLight = Color(0xFFF5EDE3);
  static const _surface = Color(0xFFF5EFE8); // AppColors.lightBackground
  static const _border = Color(0xFFE8E2DA);
  static const _textPrimary = Color(0xFF1C2B4A);
  static const _textSecondary = Color(0xFF7A7A8A);

  @override
  void initState() {
    super.initState();
    _highlightedRequestId = widget.highlightRequestId;
    if (_highlightedRequestId != null) {
      Future.delayed(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() => _highlightedRequestId = null);
      });
    }
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final token = UserProfileStore.instance.authToken;
      final notifications = await NotificationsApi.fetchNotifications(
        token,
        limit: 100,
      );
      final requests = notifications
          .where(
            (n) =>
                !n.isRead &&
                n.title == 'New Sample Request' &&
                n.data?['requestId'] != null,
          )
          .map(_IncomingRequest.fromNotification)
          .whereType<_IncomingRequest>()
          .toList();
      if (!mounted) return;
      setState(() {
        _requests = requests;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _respond(_IncomingRequest req, String status) async {
    try {
      final token = UserProfileStore.instance.authToken;
      if (req.isOrder) {
        await OrderApi.updateOrderStatus(req.requestId, status, token ?? '');
      } else {
        await NotificationsApi.updateSampleRequestStatus(
          req.requestId,
          status,
          token,
        );
        // If a sample request is accepted, create a real order so it appears
        // in Active Orders (backend may not auto-convert). This is a client-
        // side fallback: attempt to create an order using the sample details.
        if (status == 'accepted') {
          try {
            final factoryId = UserProfileStore.instance.userId ?? '';
            final orderReq = OrderRequest(
              factoryId: factoryId,
              productName: req.productName,
              quantity: req.quantity,
              selectedSize: req.selectedSize,
              selectedColor: req.selectedColor,
              specifications: null,
              notes: req.notes ?? '',
              productData: {
                'productName': req.productName,
                'selectedSize': req.selectedSize,
                'selectedColor': req.selectedColor,
              },
            );
            await OrderApi.createOrder(orderReq, token ?? '');
          } catch (e) {
            debugPrint('Failed to create order from sample request: $e');
          }
        }
      }
      await NotificationsApi.markAsRead(req.notificationId, token);
      if (!mounted) return;
      setState(
        () => _requests.removeWhere((r) => r.requestId == req.requestId),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                status == 'accepted' ? Icons.check_circle : Icons.cancel,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  status == 'accepted'
                      ? '${req.isOrder ? "Order" : "Sample request"} accepted — the brand has been notified.'
                      : '${req.isOrder ? "Order" : "Sample request"} declined — the brand has been notified.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: status == 'accepted'
              ? Colors.green[700]
              : Colors.red[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  void _showBrandProfile(_IncomingRequest req) {
    final hasBrand = req.brandName != null && req.brandName!.isNotEmpty;
    final hasLogo = req.brandLogo != null && req.brandLogo!.isNotEmpty;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF5EFE8), // AppColors.lightBackground
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Brand logo
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _gold, width: 3),
              ),
              child: CircleAvatar(
                radius: 45,
                backgroundColor: _gold.withValues(alpha: 0.2),
                backgroundImage: hasLogo ? NetworkImage(req.brandLogo!) : null,
                child: !hasLogo
                    ? Text(
                        hasBrand ? req.brandName![0].toUpperCase() : 'B',
                        style: const TextStyle(
                          color: _gold,
                          fontWeight: FontWeight.w800,
                          fontSize: 32,
                          fontFamily: 'Crimson',
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            // Brand name
            Text(
              hasBrand ? req.brandName! : 'Unknown Brand',
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: _navy,
              ),
            ),
            const SizedBox(height: 6),
            // Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _goldLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _gold.withValues(alpha: 0.5)),
              ),
              child: Text(
                req.isOrder
                    ? 'Placed a Factory Order'
                    : 'Requested a Product Sample',
                style: const TextStyle(
                  color: _gold,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            // Details
            if (req.brandDescription != null &&
                req.brandDescription!.isNotEmpty)
              _brandInfoRow(Icons.info_outline, 'About', req.brandDescription!),
            if (req.brandLocation != null && req.brandLocation!.isNotEmpty)
              _brandInfoRow(
                Icons.location_on_outlined,
                'Location',
                req.brandLocation!,
              ),
            if (req.brandCategory != null && req.brandCategory!.isNotEmpty)
              _brandInfoRow(
                Icons.category_outlined,
                'Category',
                req.brandCategory!,
              ),
            if (req.brandIndustry != null && req.brandIndustry!.isNotEmpty)
              _brandInfoRow(
                Icons.business_outlined,
                'Industry',
                req.brandIndustry!,
              ),
            if (req.brandContact != null && req.brandContact!.isNotEmpty)
              _brandInfoRow(Icons.phone_outlined, 'Contact', req.brandContact!),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _brandInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: _gold),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: _textSecondary,
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _textPrimary,
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        top: false,
        bottom: true,
        child: Container(
          color: AppColors.lightBackground,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top),
              _buildHeader(),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5EFE8), // AppColors.lightBackground
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _navy.withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: const Text(
              'Incoming Requests',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.navyBlue,
              ),
            ),
          ),
          if (!_isLoading && _requests.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: _gold,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: _gold.withValues(alpha: 0.4), blurRadius: 8),
                ],
              ),
              child: Text(
                '${_requests.length} pending',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: 0.3,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: _gold, strokeWidth: 2.5),
            const SizedBox(height: 16),
            Text(
              'Loading requests...',
              style: TextStyle(
                color: _textSecondary,
                fontFamily: 'Crimson',
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline,
                  size: 40,
                  color: Colors.red[400],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load requests',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 17,
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _error!,
                style: TextStyle(color: _textSecondary, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _navy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _goldLight,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.inbox_outlined, size: 48, color: _gold),
            ),
            const SizedBox(height: 20),
            Text(
              'No Incoming Requests',
              style: TextStyle(
                fontFamily: 'Crimson',
                color: _textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'When a brand places an order or requests a sample, it will appear here for your review.',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  color: _textSecondary,
                  fontSize: 15,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: _gold,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _requests.length,
        itemBuilder: (_, i) => _buildRequestCard(_requests[i]),
      ),
    );
  }

  Widget _buildRequestCard(_IncomingRequest req) {
    final hasBrand = req.brandName != null && req.brandName!.isNotEmpty;
    final hasLogo = req.brandLogo != null && req.brandLogo!.isNotEmpty;

    final isHighlighted =
        _highlightedRequestId != null && _highlightedRequestId == req.requestId;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFFFF6E5) : _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHighlighted ? const Color(0xFFE5C07B) : _border,
        ),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Card Header ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _navy,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _showBrandProfile(req),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _gold, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: _gold.withValues(alpha: 0.2),
                      backgroundImage: hasLogo
                          ? NetworkImage(req.brandLogo!)
                          : null,
                      child: !hasLogo
                          ? Text(
                              hasBrand ? req.brandName![0].toUpperCase() : 'B',
                              style: const TextStyle(
                                color: _gold,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                fontFamily: 'Crimson',
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasBrand ? req.brandName! : 'Unknown Brand',
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        req.isOrder
                            ? 'Wants to place an order with your factory'
                            : 'Wants to request a sample from your factory',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 11,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: req.isOrder
                        ? _gold.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: req.isOrder
                          ? _gold
                          : Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    req.isOrder ? 'Order' : 'Sample',
                    style: TextStyle(
                      color: req.isOrder
                          ? _gold
                          : Colors.white.withValues(alpha: 0.85),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    _formatTimeAgo(req.createdAt),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Card Body ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _goldLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        req.isOrder
                            ? Icons.shopping_cart_outlined
                            : Icons.inventory_2_outlined,
                        color: _gold,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Item: ',
                              style: TextStyle(
                                fontFamily: 'Crimson',
                                fontWeight: FontWeight.w500,
                                fontSize: 20,
                                color: _textSecondary,
                              ),
                            ),
                            TextSpan(
                              text: req.productName,
                              style: const TextStyle(
                                fontFamily: 'Crimson',
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                                color: _textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: _border, height: 1),
                const SizedBox(height: 14),
                _detailChip(
                  Icons.numbers_outlined,
                  'Quantity',
                  '${req.quantity} units',
                ),
                if (req.selectedSize != null && req.selectedSize!.isNotEmpty)
                  _detailChip(
                    Icons.straighten_outlined,
                    'Size',
                    req.selectedSize!,
                  ),
                if (req.selectedColor != null && req.selectedColor!.isNotEmpty)
                  _detailChip(
                    Icons.palette_outlined,
                    'Color',
                    req.selectedColor!,
                  ),
                if (req.notes != null && req.notes!.isNotEmpty)
                  _detailChip(Icons.notes_outlined, 'Notes', req.notes!),
                const SizedBox(height: 16),

                // ── Action Buttons ──
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showConfirmDialog(req, 'rejected'),
                        icon: Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.red[600],
                        ),
                        label: Text(
                          'Decline',
                          style: TextStyle(
                            fontFamily: 'Crimson',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Colors.red[600],
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.red[300]!),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () => _showConfirmDialog(req, 'accepted'),
                        icon: const Icon(Icons.check, size: 16),
                        label: Text(
                          req.isOrder ? 'Accept Order' : 'Accept Request',
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailChip(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 15, color: _textSecondary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              color: _textSecondary,
              fontSize: 13,
              fontFamily: 'Crimson',
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _textPrimary,
                fontSize: 13,
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showConfirmDialog(_IncomingRequest req, String status) async {
    final isAccept = status == 'accepted';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isAccept
              ? 'Accept ${req.isOrder ? "Order" : "Sample Request"}?'
              : 'Decline ${req.isOrder ? "Order" : "Sample Request"}?',
          style: const TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        content: Text(
          isAccept
              ? 'You\'re confirming this ${req.isOrder ? "order" : "sample request"} from ${req.brandName ?? "this brand"} for "${req.productName}". They will be notified once confirmed.'
              : 'You\'re declining this ${req.isOrder ? "order" : "sample request"} from ${req.brandName ?? "this brand"} for "${req.productName}". They will be notified of your decision.',
          style: TextStyle(
            color: _textSecondary,
            fontFamily: 'Crimson',
            fontSize: 15,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: _textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isAccept ? _navy : Colors.red[600],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(isAccept ? 'Confirm & Accept' : 'Decline'),
          ),
        ],
      ),
    );
    if (confirmed == true) _respond(req, status);
  }
}
