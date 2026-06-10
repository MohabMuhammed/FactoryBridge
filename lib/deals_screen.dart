import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constants/colors.dart';
import 'api/api_config.dart';
import 'services/auto_refresh_route_aware.dart';
import 'services/safe_state_mixin.dart';

class DealsScreen extends StatefulWidget {
  static const routeName = '/deals';
  const DealsScreen({super.key});

  @override
  State<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen>
    with AutoRefreshRouteAware, SafeStateMixin {
  List<Map<String, dynamic>> _factories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDeals();
  }

  Future<void> _loadDeals() async {
    safeSetState(() => _isLoading = true);
    try {
      final url = apiUri('factory/all-offers');
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        print('DEALS DATA: ${body}');

        safeSetState(() {
          _factories = List<Map<String, dynamic>>.from(body['data'] ?? []);
        });
      }
    } catch (_) {}
    safeSetState(() => _isLoading = false);
  }

  void _showOfferDetails(
    Map<String, dynamic> offer,
    Map<String, dynamic> factory,
  ) {
    final expiry = offer['expiryDate'] != null
        ? DateTime.tryParse(offer['expiryDate'])
        : null;
    final isExpired = expiry != null && expiry.isBefore(DateTime.now());

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Discount badge
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isExpired ? Colors.grey : AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${(offer['discountPercent'] ?? 0).toString()}% OFF',

                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                    fontSize: 32,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              offer['title'] ?? '',
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: AppColors.navyBlue,
              ),
            ),
            const SizedBox(height: 8),
            // Factory name
            Row(
              children: [
                const Icon(Icons.factory, size: 16, color: Colors.black45),
                const SizedBox(width: 6),
                Text(
                  factory['factoryName'] ?? '',
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (offer['minimumOrder'] != null &&
                offer['minimumOrder'].toString().isNotEmpty) ...[
              Row(
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 16,
                    color: Colors.black45,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Minimum Order: ${offer['minimumOrder']}',
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            if (offer['description'] != null &&
                offer['description'].toString().isNotEmpty) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.black45,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      offer['description'],
                      style: const TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            if (expiry != null)
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: isExpired ? Colors.red : Colors.green,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isExpired
                        ? 'Expired'
                        : 'Expires: ${expiry.day}/${expiry.month}/${expiry.year}',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 15,
                      color: isExpired ? Colors.red : Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Got it!',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void refreshOnResume() => _loadDeals();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.navyBlue,
        title: const Text(
          'Deals 🏷️',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            )
          : _factories.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    size: 64,
                    color: Colors.black26,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No deals available yet.',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 16,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadDeals,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _factories.length,
                itemBuilder: (_, i) => _buildFactoryDealsCard(_factories[i]),
              ),
            ),
    );
  }

  Widget _buildFactoryDealsCard(Map<String, dynamic> factory) {
    final offers = List<Map<String, dynamic>>.from(factory['offers'] ?? []);
    final activeOffers = offers.where((o) => o['isActive'] == true).toList();
    if (activeOffers.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.08),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Factory Header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: AppColors.navyBlue,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.accentBeige,
                  backgroundImage:
                      factory['logo'] != null &&
                          factory['logo'].toString().isNotEmpty
                      ? NetworkImage(factory['logo'])
                      : null,
                  child:
                      factory['logo'] == null ||
                          factory['logo'].toString().isEmpty
                      ? const Icon(
                          Icons.factory,
                          color: AppColors.navyBlue,
                          size: 24,
                        )
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        factory['factoryName'] ?? '',
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                      if (factory['location'] != null)
                        Text(
                          factory['location'],
                          style: TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBeige,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${activeOffers.length} offer${activeOffers.length > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.navyBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Offers Grid
          Padding(
            padding: const EdgeInsets.all(14),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.4,
              ),
              itemCount: activeOffers.length,
              itemBuilder: (_, i) => _buildOfferCard(activeOffers[i], factory),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(
    Map<String, dynamic> offer,
    Map<String, dynamic> factory,
  ) {
    final expiry = offer['expiryDate'] != null
        ? DateTime.tryParse(offer['expiryDate'])
        : null;
    final isExpired = expiry != null && expiry.isBefore(DateTime.now());

    return GestureDetector(
      onTap: () => _showOfferDetails(offer, factory),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isExpired
              ? Colors.grey.shade100
              : AppColors.primaryBlue.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isExpired
                ? Colors.grey.shade300
                : AppColors.primaryBlue.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isExpired ? Colors.grey : AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${offer['discountPercent']}% OFF',
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
            Text(
              offer['title'] ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: isExpired ? Colors.grey : AppColors.navyBlue,
              ),
            ),
            Row(
              children: [
                Icon(Icons.touch_app, size: 12, color: Colors.black38),
                const SizedBox(width: 4),
                const Text(
                  'Tap for details',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 11,
                    color: Colors.black38,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
