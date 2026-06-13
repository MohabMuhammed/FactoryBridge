import 'package:flutter/material.dart';
import '../api/contract_api.dart';
import 'profile_data_store.dart';
import 'constants/colors.dart';
import 'services/safe_state_mixin.dart';

class ContractPage extends StatefulWidget {
  final String orderId;
  const ContractPage({super.key, required this.orderId});

  @override
  State<ContractPage> createState() => _ContractPageState();
}

class _ContractPageState extends State<ContractPage> with SafeStateMixin {
  Map<String, dynamic>? _contract;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadContract();
  }

  Future<void> _loadContract() async {
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      final data = await ContractApi.getContractByOrder(widget.orderId, token);
      safeSetState(() {
        _contract = data;
        _isLoading = false;
      });
    } catch (e) {
      safeSetState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _approve() async {
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      final role = UserProfileStore.instance.current?.userType ?? 'brand';
      await ContractApi.approveContract(_contract!['_id'], role, token);
      _loadContract();
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _reject() async {
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      await ContractApi.rejectContract(_contract!['_id'], token);
      _loadContract();
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _notifyBrand() async {
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      await ContractApi.notifyBrand(_contract!['_id'], token);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Brand notified successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'brand_approved':
      case 'factory_approved':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'active':
        return 'Active';
      case 'rejected':
        return 'Rejected';
      case 'brand_approved':
        return 'Waiting Factory';
      case 'factory_approved':
        return 'Waiting Brand';
      default:
        return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.lightBackground,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.lightBackground,
        appBar: AppBar(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          title: const Text('Contract Details'),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.errorRed,
              ),
              const SizedBox(height: 16),
              const Text('Failed to load contract'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadContract,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final order = _contract!['order'] as Map<String, dynamic>? ?? {};
    final factoryInfo =
        _contract!['factoryInfo'] as Map<String, dynamic>? ?? {};
    final brandInfo = _contract!['brandInfo'] as Map<String, dynamic>? ?? {};
    final status = _contract!['status'] ?? 'pending';
    final terms = List<String>.from(_contract!['terms'] ?? []);
    final contractId = _contract!['_id']
        .toString()
        .substring(0, 8)
        .toUpperCase();
  final totalPrice = _contract!['totalPrice'] ?? order['totalPrice'];
final deposit = _contract!['deposit'] ?? order['deposit'];
    final remaining = (totalPrice != null && deposit != null)
        ? (totalPrice - deposit)
        : null;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        title: const Text(
          'Contract Agreement',
          style: TextStyle(fontFamily: 'Crimson', fontSize: 22),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Header ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    'Contract #$contractId',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Crimson',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(status).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _statusColor(status)),
                    ),
                    child: Text(
                      _statusLabel(status),
                      style: TextStyle(
                        color: _statusColor(status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Parties ──
            _sectionCard(
              title: 'Parties',
              icon: Icons.handshake_outlined,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 620;
                  return isNarrow
                      ? Column(
                          children: [
                            _partyCard(
                              title: 'Factory Information',
                              icon: Icons.factory_outlined,
                              items: {
                                'Factory Name': factoryInfo['name'] ?? '-',
                                'Owner Name': factoryInfo['ownerName'] ?? '-',
                                'Email': factoryInfo['email'] ?? '-',
                              },
                            ),
                            const SizedBox(height: 12),
                            _partyCard(
                              title: 'Brand Information',
                              icon: Icons.store_outlined,
                              items: {
                                'Brand Name': brandInfo['name'] ?? '-',
                                'Representative':
                                    brandInfo['representative'] ?? '-',
                                'Email': brandInfo['email'] ?? '-',
                                'Phone': brandInfo['phone'] ?? '-',
                              },
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _partyCard(
                                title: 'Factory Information',
                                icon: Icons.factory_outlined,
                                items: {
                                  'Factory Name': factoryInfo['name'] ?? '-',
                                  'Owner Name': factoryInfo['ownerName'] ?? '-',
                                  'Email': factoryInfo['email'] ?? '-',
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _partyCard(
                                title: 'Brand Information',
                                icon: Icons.store_outlined,
                                items: {
                                  'Brand Name': brandInfo['name'] ?? '-',
                                  'Representative':
                                      brandInfo['representative'] ?? '-',
                                  'Email': brandInfo['email'] ?? '-',
                                  'Phone': brandInfo['phone'] ?? '-',
                                },
                              ),
                            ),
                          ],
                        );
                },
              ),
            ),

            const SizedBox(height: 12),

            // ── Agreement + Payment ──
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 620;
                return isNarrow
                    ? Column(
                        children: [
                          _sectionCard(
                            title: 'Agreement Details',
                            icon: Icons.inventory_2_outlined,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _infoRow(
                                  'Product Type',
                                  order['productName'] ?? '-',
                                ),
                                _infoRow(
                                  'Quantity',
                                  '${order['quantity'] ?? '-'}',
                                ),
                                _infoRow(
                                  'Materials',
                                  order['materials'] ?? '-',
                                ),
                                _infoRow('Size', order['selectedSize'] ?? '-'),
                                _infoRow(
                                  'Urgency Level',
                                  order['manufacturingTime'] ?? '-',
                                ),
                                _infoRow(
                                  'Delivery Date',
                                  order['deliveryDate'] != null
                                      ? DateTime.parse(
                                          order['deliveryDate'],
                                        ).toLocal().toString().split(' ')[0]
                                      : '-',
                                ),
                                _infoRow(
                                  'Shipping',
                                  order['shippingMethod'] ?? '-',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          _sectionCard(
                            title: 'Payment Terms',
                            icon: Icons.payments_outlined,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _infoRow(
                                  'Total Price',
                                  totalPrice != null ? '$totalPrice EGP' : '-',
                                ),
                                _infoRow(
                                  'Deposit',
                                  deposit != null ? '$deposit EGP' : '-',
                                ),
                                _infoRow(
                                  'Remaining',
                                  remaining != null ? '$remaining EGP' : '-',
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _sectionCard(
                              title: 'Agreement Details',
                              icon: Icons.inventory_2_outlined,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _infoRow(
                                    'Product Type',
                                    order['productName'] ?? '-',
                                  ),
                                  _infoRow(
                                    'Quantity',
                                    '${order['quantity'] ?? '-'}',
                                  ),
                                  _infoRow(
                                    'Materials',
                                    order['materials'] ?? '-',
                                  ),
                                  _infoRow(
                                    'Size',
                                    order['selectedSize'] ?? '-',
                                  ),
                                  _infoRow(
                                    'Urgency Level',
                                    order['manufacturingTime'] ?? '-',
                                  ),
                                  _infoRow(
                                    'Delivery Date',
                                    order['deliveryDate'] != null
                                        ? DateTime.parse(
                                            order['deliveryDate'],
                                          ).toLocal().toString().split(' ')[0]
                                        : '-',
                                  ),
                                  _infoRow(
                                    'Shipping',
                                    order['shippingMethod'] ?? '-',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _sectionCard(
                              title: 'Payment Terms',
                              icon: Icons.payments_outlined,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _infoRow(
                                    'Total Price',
                                    totalPrice != null
                                        ? '$totalPrice EGP'
                                        : '-',
                                  ),
                                  _infoRow(
                                    'Deposit',
                                    deposit != null ? '$deposit EGP' : '-',
                                  ),
                                  _infoRow(
                                    'Remaining',
                                    remaining != null ? '$remaining EGP' : '-',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
              },
            ),

            const SizedBox(height: 12),

            // ── Responsibilities ──
            _sectionCard(
              title: 'Responsibilities',
              icon: Icons.shield_outlined,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 620;
                  return isNarrow
                      ? Column(
                          children: [
                            _responsibilityCard(
                              title: 'Factory Responsibilities',
                              items: [
                                'Ensure product quality meets agreed standards',
                                'Deliver production on time',
                                'Use agreed-upon materials',
                                'Provide regular updates',
                              ],
                            ),
                            const SizedBox(height: 12),
                            _responsibilityCard(
                              title: 'Brand Responsibilities',
                              items: [
                                'Make payments on time',
                                'Provide accurate designs and details',
                                'Approve samples within the agreed time',
                                'Communicate any changes in advance',
                              ],
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _responsibilityCard(
                                title: 'Factory Responsibilities',
                                items: [
                                  'Ensure product quality meets agreed standards',
                                  'Deliver production on time',
                                  'Use agreed-upon materials',
                                  'Provide regular updates',
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _responsibilityCard(
                                title: 'Brand Responsibilities',
                                items: [
                                  'Make payments on time',
                                  'Provide accurate designs and details',
                                  'Approve samples within the agreed time',
                                  'Communicate any changes in advance',
                                ],
                              ),
                            ),
                          ],
                        );
                },
              ),
            ),

            const SizedBox(height: 12),

            // ── Terms ──
            _sectionCard(
              title: 'Terms & Conditions',
              icon: Icons.gavel_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: terms
                    .map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: AppColors.primaryBlue,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                t,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),

            const SizedBox(height: 24),

            // ── Buttons ──
            if (status == 'pending' ||
                status == 'brand_approved' ||
                status == 'factory_approved')
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reject,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.errorRed),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Reject',
                        style: TextStyle(
                          color: AppColors.errorRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _approve,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Accept Contract',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

            // ── Contract Active ──
            if (status == 'active')
              Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Text(
                          'Contract Active',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final role =
                            UserProfileStore.instance.current?.userType ??
                            'brand';
                        if (role == 'factory') {
                          // بعت notification للـ brand
                          _notifyBrand();
                        } else {
                          Navigator.pushNamed(
                            context,
                            '/payment',
                            arguments: _contract,
                          );
                        }
                      },
                      icon: Icon(
                        UserProfileStore.instance.current?.userType == 'factory'
                            ? Icons.notifications_outlined
                            : Icons.payment,
                        color: Colors.white,
                      ),
                      label: Text(
                        UserProfileStore.instance.current?.userType == 'factory'
                            ? 'Notify Brand'
                            : 'Proceed to Payment',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  static Widget _partyCard({
    required String title,
    required IconData icon,
    required Map<String, String> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primaryBlue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          ...items.entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.key,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  Text(
                    e.value,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _responsibilityCard({
    required String title,
    required List<String> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 16,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 14,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(item, style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: AppColors.primaryBlue, size: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
            const Divider(height: 24, color: AppColors.borderGray),
            child,
          ],
        ),
      ),
    );
  }
}
