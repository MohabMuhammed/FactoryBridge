import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'factory_home.dart';
import 'notification_bell.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api/api_config.dart';
import 'profile_data_store.dart';



// ─────────────────────────────────────────────────────────────────────────────
// MODELS
// ─────────────────────────────────────────────────────────────────────────────

class RecentRequestModel {
  final String productName;
  final int units;
  final String status; // 'QUOTED' | 'In-Prod'
  final String deadline;
  const RecentRequestModel({
    required this.productName,
    required this.units,
    required this.status,
    required this.deadline,
  });
}

class DashboardJobModel {
  final String orderNumber;
  final int progressPercent;
  final String dueDate;
  const DashboardJobModel({
    required this.orderNumber,
    required this.progressPercent,
    required this.dueDate,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// FACTORY DASHBOARD SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class FactoryDashboardScreen extends StatefulWidget {
  static const routeName = '/factory-dashboard';
  const FactoryDashboardScreen({super.key});

  @override
  State<FactoryDashboardScreen> createState() => _FactoryDashboardScreenState();
}

class _FactoryDashboardScreenState extends State<FactoryDashboardScreen> {
  // TODO: replace remaining stats with API — GET /factory/dashboard
 int _pendingQuotes = 2;
int _activeOrders = 1;
List<Map<String, dynamic>> _offers = [];
bool _offersLoading = false;

  static const List<DashboardJobModel> _recentJobs = [
    DashboardJobModel(
      orderNumber: '123456',
      progressPercent: 38,
      dueDate: '10/5/2026',
    ),
    DashboardJobModel(
      orderNumber: '123457',
      progressPercent: 72,
      dueDate: '15/5/2026',
    ),
  ];

  @override
void initState() {
  super.initState();
  _loadOffers();
}
Future<void> _loadOffers() async {
  setState(() => _offersLoading = true);
  try {
    final token = UserProfileStore.instance.authToken;
    final url = apiUri('factory/offers');
    final res = await http.get(url, headers: {
      'Authorization': 'Bearer $token',
    });
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      setState(() {
        _offers = List<Map<String, dynamic>>.from(body['data'] ?? []);
      });
    }
  } catch (_) {}
  setState(() => _offersLoading = false);
}

Future<void> _deleteOffer(String offerId) async {
  try {
    final token = UserProfileStore.instance.authToken;
    final url = apiUri('factory/offers/$offerId');
    await http.delete(url, headers: {'Authorization': 'Bearer $token'});
    _loadOffers();
  } catch (_) {}
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          Container(
            color: AppColors.lightBackground,
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  const Divider(height: 1, color: AppColors.borderGray),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {},
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Dashboard',
                              style: TextStyle(
                                fontFamily: 'Crimson',
                                fontWeight: FontWeight.w700,
                                fontSize: 28,
                                color: AppColors.navyBlue,
                              ),
                            ),
                            const Text(
                              "Here's your overview",
                              style: TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 13,
                                color: Colors.black45,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _statCard(
                              title: 'Pending quotes',
                              value: '$_pendingQuotes',
                              icon: Icons.attach_money,
                              iconColor: const Color(0xFF2E7D32),
                            ),
                            const SizedBox(height: 14),
                            _statCard(
                              title: 'Active orders',
                              value: '$_activeOrders',
                              icon: Icons.inventory_2,
                              iconColor: Colors.purple,
                            ),
                            _recentJobsCard(),
                            const SizedBox(height: 14),
                            _myOffersCard(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FactoryNavBar(selectedIndex: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FactoryBridge',
                style: TextStyle(
                  fontFamily: 'Lobster',
                  fontSize: 28,
                  color: AppColors.navyBlue,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                'Bridging Factories to Fashion',
                style: TextStyle(
                  fontFamily: 'Lobster',
                  fontSize: 12,
                  color: AppColors.navyBlue.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
          const Spacer(),
          const NotificationBellWidget(color: AppColors.navyBlue, size: 25),
        ],
      ),
    );
  }

  static Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    Color iconColor = AppColors.accentBeige,
    double valueFontSize = 36,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.12),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.06),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: valueFontSize,
                  color: AppColors.navyBlue,
                ),
              ),
              Icon(icon, size: 42, color: iconColor),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _recentJobsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.12),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.06),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent production jobs',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: AppColors.navyBlue,
            ),
          ),
          Text(
            'Current manufacturing orders',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 12,
              color: AppColors.navyBlue.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 14),
          ..._recentJobs.map((job) => _jobItem(job)),
        ],
      ),
    );
  }

  static Widget _jobItem(DashboardJobModel job) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Order #${job.orderNumber}',
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: AppColors.navyBlue,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${job.progressPercent}% Complete',
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 11,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: job.progressPercent / 100.0,
            minHeight: 6,
            backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.primaryBlue,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Due ${job.dueDate}',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontSize: 12,
            color: AppColors.navyBlue.withValues(alpha: 0.75),
          ),
        ),
        const Divider(height: 24, color: Color(0xFFEEEEEE)),
      ],
    );
  }
  Widget _myOffersCard() {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.12)),
      boxShadow: const [
        BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.06), blurRadius: 12, offset: Offset(0, 6)),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Offers',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: AppColors.navyBlue,
              ),
            ),
            TextButton.icon(
              onPressed: _showAddOfferDialog,
              icon: const Icon(Icons.add, size: 18, color: AppColors.primaryBlue),
              label: const Text(
                'Add Offer',
                style: TextStyle(fontFamily: 'Crimson', color: AppColors.primaryBlue),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_offersLoading)
          const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
        else if (_offers.isEmpty)
          const Text(
            'No offers yet. Add your first offer!',
            style: TextStyle(fontFamily: 'Crimson', color: Colors.black45, fontSize: 14),
          )
        else
          ..._offers.map((offer) => _offerItem(offer)),
      ],
    ),
  );
}

Widget _offerItem(Map<String, dynamic> offer) {
  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.primaryBlue.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.15)),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '${offer['discountPercent']}%',
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                offer['title'] ?? '',
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.navyBlue,
                ),
              ),
              Text(
                'Min. order: ${offer['minimumOrder'] ?? ''}',
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
          onPressed: () => _deleteOffer(offer['_id']),
        ),
      ],
    ),
  );
}

void _showAddOfferDialog() {
  final titleCtrl = TextEditingController();
  final discountCtrl = TextEditingController();
  final minOrderCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  DateTime? _selectedDate; // ✅ هنا

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Add Offer', style: TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title', hintText: 'e.g. Bulk Order Discount')),
            const SizedBox(height: 8),
            TextField(controller: discountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount %', hintText: 'e.g. 50')),
            const SizedBox(height: 8),
            TextField(controller: minOrderCtrl, decoration: const InputDecoration(labelText: 'Minimum Order', hintText: 'e.g. 200 units')),
            const SizedBox(height: 8),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description'), maxLines: 2),
            const SizedBox(height: 8),
StatefulBuilder(
  builder: (ctx2, setDialogState) => GestureDetector(
    onTap: () async {
      final picked = await showDatePicker(
        context: ctx2,
        initialDate: DateTime.now().add(const Duration(days: 30)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );
      if (picked != null) {
        setDialogState(() => _selectedDate = picked);
      }
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade400)),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            _selectedDate == null
                ? 'Expiry Date (optional)'
                : 'Expires: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 16,
              color: _selectedDate == null ? Colors.grey : Colors.black87,
            ),
          ),
        ],
      ),
    ),
  ),
),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
          onPressed: () async {
            Navigator.pop(ctx);
            try {
              final token = UserProfileStore.instance.authToken;
              final url = apiUri('factory/offers');
              await http.post(
                url,
                headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
                body: jsonEncode({
                  'title': titleCtrl.text,
                  'discountPercent': int.tryParse(discountCtrl.text.trim()) ?? 0,
                  'minimumOrder': minOrderCtrl.text,
                  'description': descCtrl.text,
                  'expiryDate': _selectedDate?.toIso8601String(), // ✅ هنا

                }),
              );
              _loadOffers();
            } catch (_) {}
          },
          child: const Text('Add', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
}
