import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constants/colors.dart';
import 'api/api_config.dart';
import 'profile_data_store.dart';
import 'services/safe_state_mixin.dart';
import 'chat_conversation_screen.dart';
import 'models/chat_models.dart';

//        ****Admin Credentials****
// Email: admin2@factorybridge.com
// Password: 12341234

class AdminDashboardScreen extends StatefulWidget {
  static const routeName = '/admin-dashboard';
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SafeStateMixin, SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _factories = [];
  List<Map<String, dynamic>> _brands = [];
  List<Map<String, dynamic>> _requests = [];
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _suspendedUsers = [];

  bool _loadingUsers = true;
  bool _loadingFactories = true;
  bool _loadingBrands = true;
  bool _loadingRequests = true;
  bool _loadingReports = true;
  bool _loadingSuspended = true;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<Map<String, dynamic>> get _filteredUsers => _users
      .where(
        (u) =>
            (u['name'] ?? '').toLowerCase().contains(_searchQuery) ||
            (u['email'] ?? '').toLowerCase().contains(_searchQuery) ||
            (u['role'] ?? '').toLowerCase().contains(_searchQuery),
      )
      .toList();

  List<Map<String, dynamic>> get _filteredFactories => _factories
      .where(
        (f) =>
            (f['factoryName'] ?? '').toLowerCase().contains(_searchQuery) ||
            (f['location'] ?? '').toLowerCase().contains(_searchQuery) ||
            (f['productCategories'] ?? '').toLowerCase().contains(_searchQuery),
      )
      .toList();

  List<Map<String, dynamic>> get _filteredBrands => _brands
      .where(
        (b) =>
            (b['brandName'] ?? '').toLowerCase().contains(_searchQuery) ||
            (b['location'] ?? '').toLowerCase().contains(_searchQuery) ||
            (b['productCategories'] ?? '').toLowerCase().contains(_searchQuery),
      )
      .toList();

  int get _pendingRequests =>
      _requests.where((r) => r['status'] == 'pending').length;
  int get _acceptedRequests =>
      _requests.where((r) => r['status'] == 'accepted').length;
  int get _rejectedRequests =>
      _requests.where((r) => r['status'] == 'rejected').length;

  Map<String, int> get _topCategories {
    final Map<String, int> counts = {};
    for (final f in _factories) {
      final cats = (f['productCategories'] ?? '').toString().split(',');
      for (final c in cats) {
        final cat = c.trim();
        if (cat.isNotEmpty) counts[cat] = (counts[cat] ?? 0) + 1;
      }
    }
    for (final b in _brands) {
      final cats = (b['productCategories'] ?? '').toString().split(',');
      for (final c in cats) {
        final cat = c.trim();
        if (cat.isNotEmpty) counts[cat] = (counts[cat] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted.take(5));
  }

  List<Map<String, dynamic>> get _recentActivity {
    final activity = <Map<String, dynamic>>[];
    for (final r in _requests.take(10)) {
      final brandName =
          r['brand']?['brandName'] ?? r['brand']?['name'] ?? 'A brand';
      final factoryName =
          r['factory']?['factoryName'] ?? r['factory']?['name'] ?? 'a factory';
      final status = r['status'] ?? 'pending';
      activity.add({
        'icon': status == 'accepted'
            ? Icons.check_circle
            : status == 'rejected'
            ? Icons.cancel
            : Icons.hourglass_empty,
        'color': status == 'accepted'
            ? Colors.green
            : status == 'rejected'
            ? Colors.red
            : Colors.orange,
        'text': '$brandName → $factoryName',
        'sub': 'Request $status • ${r['productName'] ?? ''}',
        'date': r['createdAt'] ?? '',
      });
    }
    for (final u in _users.take(5)) {
      activity.add({
        'icon': Icons.person_add,
        'color': AppColors.primaryBlue,
        'text': u['name'] ?? 'New user',
        'sub': 'Joined as ${u['role'] ?? 'user'}',
        'date': u['createdAt'] ?? '',
      });
    }
    return activity.take(15).toList();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    _loadUsers();
    _loadFactories();
    _loadBrands();
    _loadRequests();
    _loadReports();
    _loadSuspendedUsers();
  }

  Future<void> _loadUsers() async {
    safeSetState(() => _loadingUsers = true);
    try {
      final res = await http.get(apiUri('auth/admin/users'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        safeSetState(
          () => _users = List<Map<String, dynamic>>.from(body['data'] ?? []),
        );
      }
    } catch (_) {}
    safeSetState(() => _loadingUsers = false);
  }

  Future<void> _loadFactories() async {
    safeSetState(() => _loadingFactories = true);
    try {
      final res = await http.get(apiUri('factory/admin/all'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        safeSetState(
          () =>
              _factories = List<Map<String, dynamic>>.from(body['data'] ?? []),
        );
      }
    } catch (_) {}
    safeSetState(() => _loadingFactories = false);
  }

  Future<void> _loadBrands() async {
    safeSetState(() => _loadingBrands = true);
    try {
      final res = await http.get(apiUri('brand/admin/all'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        safeSetState(
          () => _brands = List<Map<String, dynamic>>.from(body['data'] ?? []),
        );
      }
    } catch (_) {}
    safeSetState(() => _loadingBrands = false);
  }

  Future<void> _loadRequests() async {
    safeSetState(() => _loadingRequests = true);
    try {
      final res = await http.get(apiUri('sampleRequests/admin/all'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        safeSetState(
          () => _requests = List<Map<String, dynamic>>.from(body['data'] ?? []),
        );
      }
    } catch (_) {}
    safeSetState(() => _loadingRequests = false);
  }

  Future<void> _loadReports() async {
    safeSetState(() => _loadingReports = true);
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      final res = await http.get(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/privacy/admin/reports',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        safeSetState(
          () =>
              _reports = List<Map<String, dynamic>>.from(body['reports'] ?? []),
        );
      }
    } catch (_) {}
    safeSetState(() => _loadingReports = false);
  }

  Future<void> _loadSuspendedUsers() async {
    safeSetState(() => _loadingSuspended = true);
    try {
      final res = await http.get(apiUri('auth/admin/users'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final all = List<Map<String, dynamic>>.from(body['data'] ?? []);
        safeSetState(
          () => _suspendedUsers = all
              .where((u) => u['isSuspended'] == true)
              .toList(),
        );
      }
    } catch (_) {}
    safeSetState(() => _loadingSuspended = false);
  }

  Future<void> _unsuspendUser(String userId) async {
    final token = UserProfileStore.instance.authToken ?? '';
    await http.patch(
      Uri.parse(
        'https://factorybridge-backend-production-5b48.up.railway.app/api/auth/admin/users/$userId/unsuspend',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    _loadSuspendedUsers();
    _loadUsers();
  }

  Future<void> _deleteUser(String userId) async {
    final confirm = await _showConfirmDialog(
      'Delete User',
      'Are you sure you want to delete this user?',
    );
    if (!confirm) return;
    try {
      await http.delete(apiUri('auth/admin/users/$userId'));
      _loadUsers();
    } catch (_) {}
  }

  Future<void> _deleteFactory(String factoryId) async {
    final confirm = await _showConfirmDialog(
      'Delete Factory',
      'Are you sure you want to delete this factory?',
    );
    if (!confirm) return;
    try {
      await http.delete(apiUri('factory/admin/$factoryId'));
      _loadFactories();
    } catch (_) {}
  }

  Future<void> _deleteBrand(String brandId) async {
    final confirm = await _showConfirmDialog(
      'Delete Brand',
      'Are you sure you want to delete this brand?',
    );
    if (!confirm) return;
    try {
      await http.delete(apiUri('brand/admin/$brandId'));
      _loadBrands();
    } catch (_) {}
  }

  Future<void> _deleteUserFromReport(String? userId) async {
    if (userId == null) return;
    final confirm = await _showConfirmDialog(
      'Delete Account',
      'Are you sure you want to delete this account?',
    );
    if (!confirm) return;
    await http.delete(apiUri('auth/admin/users/$userId'));
    _loadReports();
    _loadUsers();
  }

  Future<void> _markReportResolved(String? reportId) async {
    if (reportId == null) return;
    final token = UserProfileStore.instance.authToken ?? '';
    await http.patch(
      Uri.parse(
        'https://factorybridge-backend-production-5b48.up.railway.app/api/privacy/admin/reports/$reportId',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': 'resolved'}),
    );
    _loadReports();
  }

  // ================== VIEW CONTRACT ==================

  Future<void> _viewContract(String orderId) async {
    final token = UserProfileStore.instance.authToken ?? '';
    try {
      final res = await http.get(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/contracts/order/$orderId',
        ),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        final contract = jsonDecode(res.body);
        _showContractSheet(contract);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No contract found for this order')),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to load contract')));
    }
  }

  void _showContractSheet(Map<String, dynamic> c) {
    final terms = List<String>.from(c['terms'] ?? []);
    final order = c['order'] as Map<String, dynamic>? ?? {};
    final status = c['status'] ?? 'pending';
    final statusColor =
        {
          'active': Colors.green,
          'pending': Colors.orange,
          'brand_approved': Colors.blue,
          'factory_approved': Colors.blue,
          'rejected': Colors.red,
        }[status] ??
        Colors.grey;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                const Icon(
                  Icons.description_outlined,
                  color: AppColors.navyBlue,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Contract Details',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: AppColors.navyBlue,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 12,
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _contractSection('Parties', Icons.handshake_outlined, [
              _contractRow('Brand', c['brandInfo']?['name']?.toString() ?? '-'),
              _contractRow(
                'Factory',
                c['factoryInfo']?['name']?.toString() ?? '-',
              ),
            ]),
            const SizedBox(height: 14),
            _contractSection('Order Details', Icons.receipt_outlined, [
              _contractRow('Product', order['productName'] ?? '-'),
              _contractRow('Quantity', '${order['quantity'] ?? '-'}'),
              _contractRow(
                'Delivery Date',
                order['deliveryDate']?.toString().substring(0, 10) ?? '-',
              ),
              _contractRow('Shipping', order['shippingMethod'] ?? '-'),
            ]),
            const SizedBox(height: 14),
            _contractSection('Approvals', Icons.verified_outlined, [
              _contractRow(
                'Brand Approved',
                c['brandApproved'] == true ? '✅ Yes' : '❌ No',
              ),
              _contractRow(
                'Factory Approved',
                c['factoryApproved'] == true ? '✅ Yes' : '❌ No',
              ),
            ]),
            const SizedBox(height: 14),
            _contractSection(
              'Terms & Conditions',
              Icons.gavel_outlined,
              terms.map((t) => _contractRow('•', t)).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _viewPayment(String orderId) async {
    final token = UserProfileStore.instance.authToken ?? '';
    try {
      final res = await http.get(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/orders/$orderId',
        ),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        final order = jsonDecode(res.body)['data'];
        _showPaymentSheet(order);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No payment details found')),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load payment details')),
      );
    }
  }

  void _showPaymentSheet(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.85,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.payment_outlined, color: AppColors.navyBlue),
                const SizedBox(width: 8),
                const Text(
                  'Payment Details',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: AppColors.navyBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _contractSection('Payment Info', Icons.attach_money_outlined, [
              _contractRow(
                'Total Price',
                '${order['totalPrice'] ?? '-'} ${order['currency'] ?? 'USD'}',
              ),
              _contractRow(
                'Deposit',
                '${order['deposit'] ?? '-'} ${order['currency'] ?? 'USD'}',
              ),
              _contractRow('Payment Method', order['paymentMethod'] ?? '-'),
              _contractRow(
                'Paid by Brand',
                order['isPaidByBrand'] == true ? '✅ Yes' : '❌ No',
              ),
            ]),
            const SizedBox(height: 14),
            _contractSection('Order Info', Icons.receipt_outlined, [
              _contractRow('Product', order['productName'] ?? '-'),
              _contractRow('Quantity', '${order['quantity'] ?? '-'}'),
              _contractRow('Status', order['status'] ?? '-'),
              _contractRow(
                'Delivery Date',
                order['deliveryDate']?.toString().substring(0, 10) ?? '-',
              ),
              _contractRow('Shipping', order['shippingMethod'] ?? '-'),
            ]),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _contractSection(String title, IconData icon, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8D8C4), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.navyBlue),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.navyBlue,
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          ...rows,
        ],
      ),
    );
  }

  Widget _contractRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 13,
                color: Colors.black45,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.navyBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================== END VIEW CONTRACT ==================

  Future<bool> _showConfirmDialog(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Text(
              message,
              style: const TextStyle(fontFamily: 'Crimson', fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  title.startsWith('Warn')
                      ? 'Warn'
                      : title.startsWith('Suspend')
                      ? 'Suspend'
                      : title.startsWith('Refund')
                      ? 'Refund'
                      : 'Delete',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Log Out',
          style: TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(fontFamily: 'Crimson', fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonBlue,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await UserProfileStore.instance.clearSession();
      if (mounted) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.navyBlue,
        title: const Text(
          '⚙️ Admin Dashboard',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadAll,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: Colors.white, size: 18),
              label: const Text(
                'Log Out',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.buttonBlue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentBeige,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelStyle: const TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
          tabs: [
            Tab(text: 'Users (${_users.length})'),
            Tab(text: 'Factories (${_factories.length})'),
            Tab(text: 'Brands (${_brands.length})'),
            const Tab(text: '📊 Analytics'),
            Tab(
              text:
                  '🏭 Factory Reports (${_reports.where((r) => (r['factoryName'] ?? '').toString().trim().isNotEmpty).length})',
            ),
            Tab(
              text:
                  '🏷️ Brand Reports (${_reports.where((r) => (r['brandName'] ?? '').toString().trim().isNotEmpty).length})',
            ),
            Tab(text: '🚫 Suspended (${_suspendedUsers.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          AnimatedBuilder(
            animation: _tabController,
            builder: (_, _) {
              if (_tabController.index == 3 || _tabController.index == 4)
                return const SizedBox.shrink();
              return Container(
                color: AppColors.navyBlue.withValues(alpha: 0.05),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _statChip('👤 Users', _users.length, Colors.blue),
                        const SizedBox(width: 10),
                        _statChip(
                          '🏭 Factories',
                          _factories.length,
                          Colors.green,
                        ),
                        const SizedBox(width: 10),
                        _statChip('🏷️ Brands', _brands.length, Colors.purple),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.08),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => safeSetState(
                          () => _searchQuery = v.toLowerCase().trim(),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search by name, email, location...',
                          hintStyle: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 14,
                            color: Colors.black38,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.black38,
                            size: 20,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    size: 18,
                                    color: Colors.black38,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    safeSetState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildUsersList(),
                _buildFactoriesList(),
                _buildBrandsList(),
                _buildAnalyticsTab(),
                _buildReportsListFiltered(factoryOnly: true),
                _buildReportsListFiltered(factoryOnly: false),
                _buildSuspendedList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportsList() {
    if (_loadingReports) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    }
    if (_reports.isEmpty) {
      return const Center(
        child: Text(
          'No reports yet',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontSize: 16,
            color: Colors.black45,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _reports.length,
      itemBuilder: (_, i) {
        final r = _reports[i];
        final isResolved = r['status'] == 'resolved';
        final reason = r['reason'] ?? '';
        final orderId = (r['orderId'] ?? r['order'])?.toString();
        final factoryName = r['factoryName']?.toString() ?? '';
        final brandName = r['brandName']?.toString() ?? '';

        // ── Action visibility map ──────────────────────────────────
        final showViewContract = orderId != null && orderId.isNotEmpty;
        final showWarnFactory = [
          'Product Quality',
          'Delivery Problem',
        ].contains(reason);
        final showSuspend = [
          'Fraud / Scam',
          'Contract Violation',
        ].contains(reason);
        final showContactFactory = reason != 'Other'
            ? true
            : true; // always shown
        final showWarnBrand = [
          'Payment Delay',
          'Fraud / Scam',
          'False Information',
        ].contains(reason);
        final showSuspendBrand = [
          'Fraud / Scam',
          'Order Cancellation',
        ].contains(reason);

        return GestureDetector(
          onTap: () => _showReportDetails(r),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.06),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
              border: Border.all(
                color: isResolved
                    ? Colors.green.shade100
                    : Colors.orange.shade100,
                width: 1.5,
              ),
            ),

            child: Column(
              children: [
                // ── Header ──────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isResolved
                        ? Colors.green.shade50
                        : Colors.orange.shade50,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: isResolved
                            ? Colors.green.shade100
                            : const Color(0x14FF9800),
                        child: Icon(
                          Icons.flag_rounded,
                          color: isResolved ? Colors.green : Colors.orange,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r['reporterName'] ?? '',
                              style: const TextStyle(
                                fontFamily: 'Crimson',
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.navyBlue,
                              ),
                            ),
                            Text(
                              r['reporterEmail'] ?? '',
                              style: const TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 12,
                                color: Colors.black45,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Priority badge
                      _priorityBadge(reason),
                      const SizedBox(width: 8),
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isResolved
                              ? Colors.green.shade100
                              : Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          r['status'] ?? 'pending',
                          style: TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 12,
                            color: isResolved
                                ? Colors.green.shade700
                                : Colors.orange.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Body ────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Reason chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.navyBlue.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.report_outlined,
                              size: 13,
                              color: AppColors.navyBlue,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              reason,
                              style: const TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navyBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (factoryName.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.factory_outlined,
                              size: 14,
                              color: Colors.black45,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Factory: $factoryName',
                              style: const TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],

                      if (brandName.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.storefront_outlined,
                              size: 14,
                              color: Colors.black45,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Brand: $brandName',
                              style: const TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],

                      if (orderId != null && orderId.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.receipt_outlined,
                              size: 14,
                              color: Colors.black45,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Order: $orderId',
                                style: const TextStyle(
                                  fontFamily: 'Crimson',
                                  fontSize: 12,
                                  color: Colors.black45,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if ((r['description'] ?? '').isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          r['description'],
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],

                      // ── Actions (hidden when resolved) ─────────────
                      if (!isResolved) ...[
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (reason == 'Payment Issue')
                              _actionButton(
                                label: 'View Payment',
                                icon: Icons.payment_outlined,
                                color: Colors.indigo,
                                onTap: () {
                                  if (orderId != null) _viewPayment(orderId);
                                },
                              ),
                            if (showViewContract &&
                                orderId != null &&
                                orderId.isNotEmpty)
                              _actionButton(
                                label: 'View Contract',
                                icon: Icons.description_outlined,
                                color: AppColors.primaryBlue,
                                onTap: () => _viewContract(orderId),
                              ),
                            if ([
                                  'Fraud / Scam',
                                  'Contract Violation',
                                  'Payment Issue',
                                ].contains(reason) &&
                                orderId != null &&
                                orderId.isNotEmpty)
                              _actionButton(
                                label: 'Refund Brand',
                                icon: Icons.replay_outlined,
                                color: Colors.purple,
                                onTap: () =>
                                    _refundBrand(orderId, r['_id']?.toString()),
                              ),
                            if (showSuspend)
                              _actionButton(
                                label: 'Suspend Account',
                                icon: Icons.block_outlined,
                                color: Colors.red,
                                onTap: () => _suspendUser(
                                  r['factoryName']?.toString(),
                                  reason,
                                ),
                              ),

                            if (showWarnBrand)
                              _actionButton(
                                label: 'Warn Brand',
                                icon: Icons.warning_amber_outlined,
                                color: Colors.orange.shade700,
                                onTap: () => _warnBrand(r),
                              ),
                            if (showSuspendBrand)
                              _actionButton(
                                label: 'Suspend Brand',
                                icon: Icons.block_outlined,
                                color: Colors.red,
                                onTap: () => _suspendBrand(
                                  r['brandName']?.toString(),
                                  reason,
                                ),
                              ),

                            if (showWarnFactory)
                              _actionButton(
                                label: 'Warn Factory',
                                icon: Icons.warning_amber_outlined,
                                color: Colors.amber.shade700,
                                onTap: () => _warnFactory(r),
                              ),
                            _actionButton(
                              label: 'Contact brand',
                              icon: Icons.contact_mail_outlined,
                              color: Colors.teal,
                              onTap: () => _contactBrand(r),
                            ),
                            _actionButton(
                              label: 'Resolved',
                              icon: Icons.check_circle_outline,
                              color: Colors.green,
                              onTap: () =>
                                  _markReportResolved(r['_id']?.toString()),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _priorityBadge(String reason) {
    final map = {
      'Fraud / Scam': ('Critical', Colors.red),
      'Contract Violation': ('Critical', Colors.red),
      'Payment Issue': ('High', Colors.orange),
      'Product Quality': ('Medium', Colors.blue),
      'Delivery Problem': ('Medium', Colors.blue),
      'Other': ('Low', Colors.grey),
    };
    final entry = map[reason] ?? ('Low', Colors.grey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: entry.$2.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: entry.$2.withValues(alpha: 0.4)),
      ),
      child: Text(
        entry.$1,
        style: TextStyle(
          fontFamily: 'Crimson',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: entry.$2,
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Crimson',
          fontSize: 13,
          color: Colors.white,
        ),
      ),
    );
  }

  Future<void> _contactBrand(Map<String, dynamic> report) async {
    final brandName = report['brandName']?.toString().trim() ?? '';
    if (brandName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No brand name in this report')),
      );
      return;
    }

    final token = UserProfileStore.instance.authToken ?? '';
    final adminId = UserProfileStore.instance.userId ?? '';

    try {
      final encodedName = Uri.encodeComponent(brandName);
      final res = await http.get(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/privacy/brand-owner-by-name/$encodedName',
        ),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (!mounted) return;

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final brandUserId = data['userId'] as String;

        final ids = [adminId, brandUserId]..sort();

        final conversation = ChatConversationModel(
          id: ids.join('_'),
          title: data['brandName'] ?? brandName,
          participantName: data['brandName'] ?? brandName,
          participantImageUrl: '',
          unreadCount: 0,
          lastMessage: '',
          lastUpdated: DateTime.now(),
        );

        Navigator.pushNamed(
          context,
          ChatConversationScreen.routeName,
          arguments: conversation,
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Brand "$brandName" not found')));
      }
    } catch (_) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to open chat')));
    }
  }

  Future<void> _refundBrand(String orderId, String? reportId) async {
    final confirm = await _showConfirmDialog(
      'Refund Brand',
      'Are you sure you want to refund the brand?',
    );
    if (!confirm) return;
    final token = UserProfileStore.instance.authToken ?? '';

    final report = _reports.firstWhere(
      (r) => r['_id']?.toString() == reportId,
      orElse: () => {},
    );
    final reason = report['reason'] ?? '';
    try {
      final res = await http.put(
        apiUri('orders/$orderId/refund'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'reason': reason}),
      );
      if (res.statusCode == 200) {
        if (reportId != null) await _markReportResolved(reportId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Refund processed successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
        _loadReports();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to process refund'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _warnBrand(Map<String, dynamic> report) async {
    final brandName = report['brandName']?.toString().trim() ?? '';
    if (brandName.isEmpty) return;
    final confirm = await _showConfirmDialog(
      'Warn Brand',
      'Send a warning to "$brandName"?',
    );
    if (!confirm) return;
    final token = UserProfileStore.instance.authToken ?? '';
    final reason = report['reason'] ?? '';
    try {
      final encodedName = Uri.encodeComponent(brandName);
      final lookupRes = await http.get(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/privacy/brand-owner-by-name/$encodedName',
        ),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (lookupRes.statusCode != 200) return;
      final brandUserId =
          jsonDecode(lookupRes.body)['userId']?.toString() ?? '';
      await http.post(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/notifications',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'userId': brandUserId,
          'title': '⚠️ Official Warning',
          'message': 'You have received a warning from admin due to: $reason.',
          'type': 'warning',
        }),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Warning sent to $brandName'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _suspendBrand(String? brandName, String reason) async {
    if (brandName == null || brandName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No brand info in this report')),
      );
      return;
    }

    final confirm = await _showConfirmDialog(
      'Suspend Brand',
      'Are you sure you want to suspend "$brandName"?',
    );
    if (!confirm) return;

    final token = UserProfileStore.instance.authToken ?? '';
    try {
      final encodedName = Uri.encodeComponent(brandName);
      final lookupRes = await http.get(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/privacy/brand-owner-by-name/$encodedName',
        ),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (!mounted) return;

      if (lookupRes.statusCode != 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Brand "$brandName" not found')));
        return;
      }

      final userId = jsonDecode(lookupRes.body)['userId']?.toString() ?? '';
      if (userId.isEmpty) return;

      final res = await http.patch(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/auth/admin/users/$userId/suspend',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'reason': reason}),
      );

      if (res.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$brandName has been suspended'),
            backgroundColor: Colors.orange,
          ),
        );
        _loadReports();
        _loadUsers();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to suspend brand')),
        );
      }
    }
  }

  Future<void> _warnFactory(Map<String, dynamic> report) async {
    final factoryName = report['factoryName']?.toString().trim() ?? '';
    if (factoryName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No factory info in this report')),
      );
      return;
    }

    final confirm = await _showConfirmDialog(
      'Warn Factory',
      'Send a warning to "$factoryName" about this report?',
    );
    if (!confirm) return;

    final token = UserProfileStore.instance.authToken ?? '';
    final reason = report['reason'] ?? '';

    try {
      final encodedName = Uri.encodeComponent(factoryName);
      final lookupRes = await http.get(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/privacy/factory-owner-by-name/$encodedName',
        ),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (!mounted) return;

      if (lookupRes.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Factory "$factoryName" not found')),
        );
        return;
      }

      final factoryUserId = jsonDecode(lookupRes.body)['userId'] as String;

      final res = await http.post(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/notifications',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'userId': factoryUserId,
          'title': '⚠️ Official Warning',
          'message':
              'You have received a warning from admin due to: $reason. Please review your activity to avoid further action.',
          'type': 'warning',
          'data': {'reason': reason, 'reportId': report['_id']?.toString()},
        }),
      );

      if (res.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Warning sent to $factoryName'),
              backgroundColor: Colors.amber.shade700,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to send warning')));
      }
    }
  }

  Future<void> _contactFactory(Map<String, dynamic> report) async {
    final factoryName = report['factoryName']?.toString().trim() ?? '';
    if (factoryName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No factory name in this report')),
      );
      return;
    }

    final token = UserProfileStore.instance.authToken ?? '';
    final adminId = UserProfileStore.instance.userId ?? '';

    try {
      final encodedName = Uri.encodeComponent(factoryName);
      final res = await http.get(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/privacy/factory-owner-by-name/$encodedName',
        ),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (!mounted) return;

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final factoryUserId = data['userId'] as String;

        final ids = [adminId, factoryUserId]..sort();

        final conversation = ChatConversationModel(
          id: ids.join('_'),
          title: data['factoryName'] ?? factoryName,
          participantName: data['factoryName'] ?? factoryName,
          participantImageUrl: '',
          unreadCount: 0,
          lastMessage: '',
          lastUpdated: DateTime.now(),
        );

        Navigator.pushNamed(
          context,
          ChatConversationScreen.routeName,
          arguments: conversation,
        );
      } else if (res.statusCode == 404) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Factory "$factoryName" not found in system')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not find factory contact')),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to open chat')));
    }
  }

  void _showReportDetails(Map<String, dynamic> r) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Text(
              'Report Details',
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: AppColors.navyBlue,
              ),
            ),
            const SizedBox(height: 16),

            _contractSection('Reporter', Icons.person_outline, [
              _contractRow('Name', r['reporterName'] ?? ''),
              _contractRow('Email', r['reporterEmail'] ?? ''),
            ]),
            _contractSection('Report Info', Icons.flag_outlined, [
              _contractRow('Reason', r['reason'] ?? ''),
              if ((r['factoryName'] ?? '').toString().trim().isNotEmpty)
                _contractRow('Factory', r['factoryName']),
              if ((r['brandName'] ?? '').toString().trim().isNotEmpty)
                _contractRow('Brand', r['brandName']),
              _contractRow('Status', r['status'] ?? ''),
              if ((r['description'] ?? '').isNotEmpty)
                _contractRow('Description', r['description']),
            ]),

            if ((r['screenshotUrl'] ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Screenshot',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.navyBlue,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  r['screenshotUrl'],
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Text('Failed to load image'),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _suspendUser(String? factoryName, String reason) async {
    if (factoryName == null || factoryName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No factory info in this report')),
      );
      return;
    }

    final confirm = await _showConfirmDialog(
      'Suspend Account',
      'Are you sure you want to suspend "$factoryName"?',
    );
    if (!confirm) return;

    final token = UserProfileStore.instance.authToken ?? '';
    try {
      final encodedName = Uri.encodeComponent(factoryName);
      final lookupRes = await http.get(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/privacy/factory-owner-by-name/$encodedName',
        ),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (!mounted) return;

      if (lookupRes.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Factory "$factoryName" not found')),
        );
        return;
      }

      final userId = jsonDecode(lookupRes.body)['userId']?.toString() ?? '';
      if (userId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not get factory user ID')),
        );
        return;
      }

      final res = await http.patch(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/auth/admin/users/$userId/suspend',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'reason': reason}),
      );

      if (res.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$factoryName has been suspended'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        _loadReports();
        _loadUsers();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to suspend account')),
        );
      }
    }
  }

  Widget _buildReportCard(Map<String, dynamic> r) {
    final isResolved = r['status'] == 'resolved';
    final reason = r['reason'] ?? '';
    final orderId = (r['orderId'] ?? r['order'])?.toString();
    final factoryName = r['factoryName']?.toString() ?? '';
    final brandName = r['brandName']?.toString() ?? '';
    final showViewContract = orderId != null && orderId.isNotEmpty;
    final showWarnFactory = [
      'Product Quality',
      'Delivery Problem',
    ].contains(reason);
    final isBrandReport = brandName.isNotEmpty;

    final showSuspend =
        !isBrandReport &&
        ['Fraud / Scam', 'Contract Violation'].contains(reason);
    final showWarnBrand = [
      'Payment Delay',
      'Fraud / Scam',
      'False Information',
    ].contains(reason);
    final showSuspendBrand =
        isBrandReport &&
        ['Fraud / Scam', 'Order Cancellation'].contains(reason);

    return GestureDetector(
      onTap: () => _showReportDetails(r),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.06),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isResolved ? Colors.green.shade100 : Colors.orange.shade100,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isResolved
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isResolved
                        ? Colors.green.shade100
                        : const Color(0x14FF9800),
                    child: Icon(
                      Icons.flag_rounded,
                      color: isResolved ? Colors.green : Colors.orange,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r['reporterName'] ?? '',
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.navyBlue,
                          ),
                        ),
                        Text(
                          r['reporterEmail'] ?? '',
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 12,
                            color: Colors.black45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _priorityBadge(reason),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isResolved
                          ? Colors.green.shade100
                          : Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      r['status'] ?? 'pending',
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 12,
                        color: isResolved
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navyBlue.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.report_outlined,
                          size: 13,
                          color: AppColors.navyBlue,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          reason,
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navyBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (factoryName.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.factory_outlined,
                          size: 14,
                          color: Colors.black45,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Factory: $factoryName',
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],

                  if (brandName.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 14,
                          color: Colors.black45,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Brand: $brandName',
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],

                  if (orderId != null && orderId.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.receipt_outlined,
                          size: 14,
                          color: Colors.black45,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Order: $orderId',
                            style: const TextStyle(
                              fontFamily: 'Crimson',
                              fontSize: 12,
                              color: Colors.black45,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if ((r['description'] ?? '').isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      r['description'],
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                  if (!isResolved) ...[
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (reason == 'Payment Issue')
                          _actionButton(
                            label: 'View Payment',
                            icon: Icons.payment_outlined,
                            color: Colors.indigo,
                            onTap: () {
                              if (orderId != null) _viewPayment(orderId);
                            },
                          ),
                        if (showViewContract &&
                            orderId != null &&
                            orderId.isNotEmpty)
                          _actionButton(
                            label: 'View Contract',
                            icon: Icons.description_outlined,
                            color: AppColors.primaryBlue,
                            onTap: () => _viewContract(orderId),
                          ),
                        if ([
                              'Fraud / Scam',
                              'Contract Violation',
                              'Payment Issue',
                            ].contains(reason) &&
                            orderId != null &&
                            orderId.isNotEmpty)
                          _actionButton(
                            label: 'Refund Brand',
                            icon: Icons.replay_outlined,
                            color: Colors.purple,
                            onTap: () =>
                                _refundBrand(orderId, r['_id']?.toString()),
                          ),
                        if (showSuspend)
                          _actionButton(
                            label: 'Suspend Account',
                            icon: Icons.block_outlined,
                            color: Colors.red,
                            onTap: () => _suspendUser(
                              r['factoryName']?.toString(),
                              reason,
                            ),
                          ),
                        if (showWarnBrand)
                          _actionButton(
                            label: 'Warn Brand',
                            icon: Icons.warning_amber_outlined,
                            color: Colors.orange.shade700,
                            onTap: () => _warnBrand(r),
                          ),
                        if (showSuspendBrand)
                          _actionButton(
                            label: 'Suspend Brand',
                            icon: Icons.block_outlined,
                            color: Colors.red,
                            onTap: () => _suspendBrand(
                              r['brandName']?.toString(),
                              reason,
                            ),
                          ),

                        if (showWarnFactory)
                          _actionButton(
                            label: 'Warn Factory',
                            icon: Icons.warning_amber_outlined,
                            color: Colors.amber.shade700,
                            onTap: () => _warnFactory(r),
                          ),
                        brandName.isNotEmpty
                            ? _actionButton(
                                label: 'Contact Brand',
                                icon: Icons.contact_mail_outlined,
                                color: Colors.teal,
                                onTap: () => _contactBrand(r),
                              )
                            : _actionButton(
                                label: 'Contact Factory',
                                icon: Icons.contact_mail_outlined,
                                color: Colors.teal,
                                onTap: () => _contactFactory(r),
                              ),
                        _actionButton(
                          label: 'Resolved',
                          icon: Icons.check_circle_outline,
                          color: Colors.green,
                          onTap: () =>
                              _markReportResolved(r['_id']?.toString()),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsListFiltered({required bool factoryOnly}) {
    final filtered = _reports.where((r) {
      final factoryName = (r['factoryName'] ?? '').toString().trim();
      final brandName = (r['brandName'] ?? '').toString().trim();

      if (factoryOnly) {
        return factoryName.isNotEmpty;
      } else {
        return brandName.isNotEmpty;
      }
    }).toList();

    if (_loadingReports) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    }
    if (filtered.isEmpty) {
      return const Center(
        child: Text(
          'No reports yet',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontSize: 16,
            color: Colors.black45,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (_, i) => _buildReportCard(filtered[i]),
    );
  }

  Widget _buildSuspendedList() {
    if (_loadingSuspended)
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    if (_suspendedUsers.isEmpty)
      return const Center(
        child: Text(
          'No suspended accounts',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontSize: 16,
            color: Colors.black45,
          ),
        ),
      );

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _suspendedUsers.length,
      itemBuilder: (_, i) {
        final u = _suspendedUsers[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.red.shade100),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.06),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.red.shade50,
                child: Icon(Icons.block, color: Colors.red.shade400, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      u['name'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.navyBlue,
                      ),
                    ),
                    Text(
                      u['email'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    if ((u['suspendReason'] ?? '').isNotEmpty)
                      Text(
                        'Reason: ${u['suspendReason']}',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 12,
                          color: Colors.red.shade400,
                        ),
                      ),
                  ],
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _unsuspendUser(u['_id']),
                child: const Text(
                  'Unsuspend',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Crimson',
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnalyticsTab() {
    final isLoading =
        _loadingRequests ||
        _loadingUsers ||
        _loadingFactories ||
        _loadingBrands;
    if (isLoading)
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('📈 Platform Overview'),
        const SizedBox(height: 10),
        Row(
          children: [
            _analyticsCard(
              'Total Users',
              _users.length,
              Icons.people,
              AppColors.primaryBlue,
            ),
            const SizedBox(width: 10),
            _analyticsCard(
              'Factories',
              _factories.length,
              Icons.factory,
              Colors.green,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _analyticsCard(
              'Brands',
              _brands.length,
              Icons.storefront,
              Colors.purple,
            ),
            const SizedBox(width: 10),
            _analyticsCard(
              'Total Requests',
              _requests.length,
              Icons.send_rounded,
              Colors.orange,
            ),
          ],
        ),
        const SizedBox(height: 24),
        _sectionTitle('🔗 Connection Requests'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Column(
            children: [
              _requestStatRow(
                'Pending',
                _pendingRequests,
                Colors.orange,
                _requests.isEmpty ? 0 : _pendingRequests / _requests.length,
              ),
              const SizedBox(height: 12),
              _requestStatRow(
                'Accepted',
                _acceptedRequests,
                Colors.green,
                _requests.isEmpty ? 0 : _acceptedRequests / _requests.length,
              ),
              const SizedBox(height: 12),
              _requestStatRow(
                'Rejected',
                _rejectedRequests,
                Colors.red,
                _requests.isEmpty ? 0 : _rejectedRequests / _requests.length,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.thumb_up_alt_outlined,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _requests.isEmpty
                          ? 'No requests yet'
                          : 'Acceptance rate: ${(_acceptedRequests / _requests.length * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _sectionTitle('👥 User Roles Breakdown'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Column(
            children: [
              _roleRow(
                'Factory accounts',
                _users.where((u) => u['role'] == 'factory').length,
                Colors.green,
              ),
              const SizedBox(height: 12),
              _roleRow(
                'Brand accounts',
                _users.where((u) => u['role'] == 'brand').length,
                Colors.purple,
              ),
              const SizedBox(height: 12),
              _roleRow(
                'Admin accounts',
                _users.where((u) => u['role'] == 'admin').length,
                AppColors.primaryBlue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _sectionTitle('🏆 Top Categories'),
        const SizedBox(height: 10),
        if (_topCategories.isEmpty)
          _emptyState('No category data available')
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Column(
              children: _topCategories.entries.map((e) {
                final maxVal = _topCategories.values.reduce(
                  (a, b) => a > b ? a : b,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              e.key,
                              style: const TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navyBlue,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${e.value}',
                            style: const TextStyle(
                              fontFamily: 'Crimson',
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: e.value / maxVal,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade100,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 24),
        _sectionTitle('🕐 Recent Activity'),
        const SizedBox(height: 10),
        if (_recentActivity.isEmpty)
          _emptyState('No recent activity')
        else
          Container(
            decoration: _cardDecoration(),
            child: Column(
              children: _recentActivity.asMap().entries.map((entry) {
                final i = entry.key;
                final a = entry.value;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: (a['color'] as Color).withValues(
                              alpha: 0.12,
                            ),
                            child: Icon(
                              a['icon'] as IconData,
                              color: a['color'] as Color,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a['text'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'Crimson',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navyBlue,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  a['sub'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'Crimson',
                                    fontSize: 12,
                                    color: Colors.black45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i < _recentActivity.length - 1)
                      const Divider(height: 1, indent: 56),
                  ],
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(
      fontFamily: 'Crimson',
      fontWeight: FontWeight.w700,
      fontSize: 18,
      color: AppColors.navyBlue,
    ),
  );

  Widget _analyticsCard(String label, int value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.06),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 28,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _requestStatRow(String label, int count, Color color, double ratio) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navyBlue,
                  ),
                ),
              ],
            ),
            Text(
              '$count',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: Colors.grey.shade100,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _roleRow(String label, int count, Color color) {
    final total = _users.isEmpty ? 1 : _users.length;
    return _requestStatRow(label, count, color, count / total);
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    boxShadow: const [
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, 0.06),
        blurRadius: 8,
        offset: Offset(0, 2),
      ),
    ],
  );

  Widget _emptyState(String msg) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        msg,
        style: const TextStyle(
          fontFamily: 'Crimson',
          fontSize: 15,
          color: Colors.black38,
        ),
      ),
    ),
  );

  Widget _statChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 24,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 12,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersList() {
    if (_loadingUsers)
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    final list = _filteredUsers;
    if (list.isEmpty)
      return Center(
        child: Text(
          _searchQuery.isEmpty
              ? 'No users found.'
              : 'No results for "$_searchQuery"',
          style: const TextStyle(
            fontFamily: 'Crimson',
            fontSize: 16,
            color: Colors.black45,
          ),
        ),
      );
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final user = list[i];
        final role = user['role'] ?? '';
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.06),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: role == 'factory'
                    ? Colors.green.shade100
                    : Colors.purple.shade100,
                child: Icon(
                  role == 'factory' ? Icons.factory : Icons.storefront,
                  color: role == 'factory' ? Colors.green : Colors.purple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['name'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.navyBlue,
                      ),
                    ),
                    Text(
                      user['email'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: role == 'factory'
                      ? Colors.green.shade50
                      : Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  role,
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 12,
                    color: role == 'factory'
                        ? Colors.green.shade700
                        : Colors.purple.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                  size: 20,
                ),
                onPressed: () => _deleteUser(user['_id']),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFactoriesList() {
    if (_loadingFactories)
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    final list = _filteredFactories;
    if (list.isEmpty)
      return Center(
        child: Text(
          _searchQuery.isEmpty
              ? 'No factories found.'
              : 'No results for "$_searchQuery"',
          style: const TextStyle(
            fontFamily: 'Crimson',
            fontSize: 16,
            color: Colors.black45,
          ),
        ),
      );
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final f = list[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.06),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.green.shade50,
                backgroundImage:
                    f['logo'] != null && f['logo'].toString().isNotEmpty
                    ? NetworkImage(f['logo'])
                    : null,
                child: f['logo'] == null || f['logo'].toString().isEmpty
                    ? const Icon(Icons.factory, color: Colors.green, size: 22)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f['factoryName'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.navyBlue,
                      ),
                    ),
                    Text(
                      f['location'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      f['productCategories'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 12,
                        color: Colors.black38,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                  size: 20,
                ),
                onPressed: () => _deleteFactory(f['_id']),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBrandsList() {
    if (_loadingBrands)
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    final list = _filteredBrands;
    if (list.isEmpty)
      return Center(
        child: Text(
          _searchQuery.isEmpty
              ? 'No brands found.'
              : 'No results for "$_searchQuery"',
          style: const TextStyle(
            fontFamily: 'Crimson',
            fontSize: 16,
            color: Colors.black45,
          ),
        ),
      );
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final b = list[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.06),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.purple.shade50,
                backgroundImage:
                    b['logo'] != null && b['logo'].toString().isNotEmpty
                    ? NetworkImage(b['logo'])
                    : null,
                child: b['logo'] == null || b['logo'].toString().isEmpty
                    ? const Icon(
                        Icons.storefront,
                        color: Colors.purple,
                        size: 22,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b['brandName'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.navyBlue,
                      ),
                    ),
                    Text(
                      b['location'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      b['productCategories'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 12,
                        color: Colors.black38,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                  size: 20,
                ),
                onPressed: () => _deleteBrand(b['_id']),
              ),
            ],
          ),
        );
      },
    );
  }
}
