import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'api/notifications_api.dart';
import 'profile_data_store.dart';

// Lightweight model built from a notification's data payload — no extra endpoint needed.
class _IncomingRequest {
  final String? brandName; // أضف هذا
  final String notificationId;
  final String requestId;
  final String productName;
  final int quantity;
  final String? selectedSize;
  final String? selectedColor;
  final String? notes;
  final DateTime createdAt;

  _IncomingRequest({
    
    required this.notificationId,
    required this.requestId,
    required this.productName,
    required this.quantity,
    this.selectedSize,
    this.selectedColor,
    this.notes,
    this.brandName,
    required this.createdAt,
  });

  static _IncomingRequest? fromNotification(NotificationModel n) {
    final requestId = n.data?['requestId'] as String?;
    final productName = n.data?['productName'] as String?;
    if (requestId == null || productName == null) return null;

    final qty = n.data?['quantity'];
    final productOption = n.data?['productOption'] as Map<String, dynamic>?;

    return _IncomingRequest(
      notificationId: n.id,
      requestId: requestId,
      productName: productName,
      brandName: n.data?['brandName'] as String?, // ✅ ناقص هذا

      quantity: qty is int ? qty : int.tryParse(qty?.toString() ?? '') ?? 0,
      selectedSize: productOption?['selectedSize']?.toString(),
      selectedColor: productOption?['selectedColor']?.toString(),
      notes: n.data?['notes'] as String?,
      createdAt: n.createdAt,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// INCOMING REQUESTS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class IncomingRequestsScreen extends StatefulWidget {
  static const routeName = '/incoming-requests';
  const IncomingRequestsScreen({super.key});

  @override
  State<IncomingRequestsScreen> createState() => _IncomingRequestsScreenState();
}

class _IncomingRequestsScreenState extends State<IncomingRequestsScreen> {
  List<_IncomingRequest> _requests = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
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
      // Fetch all notifications with a high limit so we don't miss any
      final notifications = await NotificationsApi.fetchNotifications(
        token,
        limit: 100,
      );
      final requests = notifications
          .where(
            (n) =>
                  n.title == 'New Order Received!' &&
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
      await NotificationsApi.updateSampleRequestStatus(
        req.requestId,
        status,
        token,
      );
      await NotificationsApi.markAsRead(req.notificationId, token);
      if (!mounted) return;
      setState(() => _requests.removeWhere((r) => r.requestId == req.requestId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'accepted'
                ? '✅ Request accepted! Brand has been notified.'
                : '❌ Request declined. Brand has been notified.',
          ),
          backgroundColor:
              status == 'accepted' ? Colors.green[600] : Colors.red[400],
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update request status')),
      );
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  @override
  Widget build(BuildContext context) {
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
              _buildHeader(),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: _buildContent(),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Row(
        children: [
          GestureDetector(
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
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Incoming Requests',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3142),
            ),
          ),
          const Spacer(),
          if (!_isLoading && _requests.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_requests.length} pending',
                style: TextStyle(
                  color: Colors.orange[800],
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  fontFamily: 'Crimson',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                'Failed to load requests',
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _load, child: const Text('Retry')),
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
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No incoming requests',
              style: TextStyle(
                fontFamily: 'Crimson',
                color: Colors.grey[600],
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'New sample requests from brands will appear here',
              style: TextStyle(
                fontFamily: 'Crimson',
                color: Colors.grey[500],
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _requests.length,
        itemBuilder: (_, i) => _buildRequestCard(_requests[i]),
      ),
    );
  }

  Widget _buildRequestCard(_IncomingRequest req) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.buttonBlue.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: icon + product name + time
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.buttonBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.buttonBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  req.productName,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Colors.black87,
                  ),
                ),
              ),
              Text(
                _formatTimeAgo(req.createdAt),
                style: TextStyle(
                  fontFamily: 'Crimson',
                  color: Colors.grey[500],
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 12),

          // Details
          _detailRow('Quantity', '${req.quantity} units'),
          if (req.brandName != null && req.brandName!.isNotEmpty) // ✅ ناقص هذا
            _detailRow('Brand', req.brandName!), // ✅ هذا السطر ناقص
          if (req.selectedSize != null && req.selectedSize!.isNotEmpty)
            _detailRow('Size', req.selectedSize!),
          if (req.selectedColor != null && req.selectedColor!.isNotEmpty)
            _detailRow('Color', req.selectedColor!),
          if (req.notes != null && req.notes!.isNotEmpty)
            _detailRow('Notes', req.notes!),

          const SizedBox(height: 14),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _respond(req, 'rejected'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red[600],
                    side: BorderSide(color: Colors.red[300]!),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Decline',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _respond(req, 'accepted'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Accept',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Crimson',
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
