import 'package:flutter/material.dart';
import 'api/order_api.dart';
import 'constants/colors.dart';
import 'services/auto_refresh_route_aware.dart';
import 'widgets/ai_assistant_bubble.dart';
import 'models/production_order_model.dart';
import 'profile_data_store.dart';
import 'widgets/role_aware_nav_bar.dart';
import 'services/safe_state_mixin.dart';
import 'payment_screen.dart';

class BrandOrderTrackingScreen extends StatefulWidget {
  static const routeName = '/brand-orders';

  const BrandOrderTrackingScreen({super.key});

  @override
  State<BrandOrderTrackingScreen> createState() =>
      _BrandOrderTrackingScreenState();
}

class _BrandOrderTrackingScreenState extends State<BrandOrderTrackingScreen>
    with SafeStateMixin, AutoRefreshRouteAware {
  bool _isLoading = true;
  String _error = '';
  List<ProductionOrderModel> _orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    safeSetState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final token = UserProfileStore.instance.authToken ?? '';
      if (token.isEmpty) {
        throw Exception('Authentication token not found');
      }

      final rawOrders = await OrderApi.getOrders(token);
      final ordered = rawOrders
          .map((item) => ProductionOrderModel.fromJson(item))
          .toList();
      ordered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (mounted) {
        safeSetState(() {
          _orders = ordered;
        });
      }
    } catch (error) {
      if (mounted) {
        safeSetState(() {
          _error = error.toString();
        });
      }
    } finally {
      if (mounted) {
        safeSetState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void refreshOnResume() => _loadOrders();

  @override
  Widget build(BuildContext context) {
    final activeOrders = _orders
        .where((order) => order.status != 'delivered' && order.status != 'done')
        .toList();
    final historyOrders = _orders
        .where((order) => order.status == 'delivered' || order.status == 'done')
        .toList();

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      extendBody: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.accentBeige,
        foregroundColor: AppColors.navyBlue,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Order Tracking',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: RefreshIndicator(
              onRefresh: _loadOrders,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error.isNotEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text(
                          'Unable to load orders',
                          style: TextStyle(
                            color: AppColors.errorRed,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(_error),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                      children: [
                        _buildSummaryCard(
                          activeOrders.length,
                          historyOrders.length,
                        ),
                        const SizedBox(height: 20),
                        if (activeOrders.isNotEmpty)
                          _buildSection('Active Orders', activeOrders),
                        if (historyOrders.isNotEmpty)
                          _buildSection('Order History', historyOrders),
                        if (_orders.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.local_shipping_outlined,
                                  size: 70,
                                  color: AppColors.navyBlue.withValues(
                                    alpha: 0.65,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'No tracked orders yet.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'When factories update your orders, they will appear here with live status and history.',
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ),
          Positioned(bottom: 97, right: 27, child: const AiAssistantBubble()),
        ],
      ),
      bottomNavigationBar: const RoleAwareNavBar(selectedIndex: 1),
    );
  }

  Widget _buildSummaryCard(int activeCount, int historyCount) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.navyBlue,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Live order progress',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tap any order for details on the latest factory status.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accentBeige,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.local_shipping,
              color: AppColors.navyBlue,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<ProductionOrderModel> orders) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        ...orders.map((order) => _buildOrderCard(order)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildOrderCard(ProductionOrderModel order) {
    final created =
        '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}';
    return GestureDetector(
      onTap: () => _showOrderDetails(order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderGray),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.productName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (order.factoryName != null &&
                          order.factoryName!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          order.factoryName!,
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        'Qty ${order.quantity} • $created',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 10,
                  ),
                  decoration: BoxDecoration(
                    color: order.getStatusColor().withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    order.getStatusDisplay(),
                    style: TextStyle(
                      color: order.getStatusColor(),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            if (order.orderId != null && order.orderId!.isNotEmpty)
              Text(
                'Order ID: ${order.orderId}',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
              ),
            if (order.orderId != null && order.orderId!.isNotEmpty)
              const SizedBox(height: 10),
            if (order.notes != null && order.notes!.isNotEmpty)
              Text(
                order.notes!,
                style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showOrderDetails(ProductionOrderModel order) async {
    final token = UserProfileStore.instance.authToken ?? '';
    if (token.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Authentication required')));
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return FutureBuilder<Map<String, dynamic>>(
          future: OrderApi.getOrderDetails(order.id, token),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(
                margin: const EdgeInsets.only(top: 80),
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: const Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return Container(
                margin: const EdgeInsets.only(top: 80),
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Unable to load order details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(snapshot.error?.toString() ?? 'Unknown error'),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            }

            final orderData = snapshot.data!;
            return Container(
              margin: const EdgeInsets.only(top: 80),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 6,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Text(
                      orderData['productName']?.toString() ?? order.productName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      orderData['status']?.toString() ?? order.status,
                      style: TextStyle(
                        color: order.getStatusColor(),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildDetailRow(
                      'Quantity',
                      orderData['quantity']?.toString() ??
                          order.quantity.toString(),
                    ),
                    _buildDetailRow('Created', _formatDate(order.createdAt)),
                    _buildDetailRow(
                      'Delivery Date',
                      orderData['deliveryDate'] != null
                          ? _formatDate(
                              DateTime.tryParse(
                                    orderData['deliveryDate'].toString(),
                                  ) ??
                                  order.createdAt,
                            )
                          : '-',
                    ),
                    _buildDetailRow(
                      'Shipping',
                      orderData['shippingMethod']?.toString() ??
                          orderData['shippingMethod']?.toString() ??
                          '-',
                    ),
                    _buildDetailRow(
                      'Payment Method',
                      orderData['paymentMethod']?.toString() ?? '-',
                    ),
                    _buildDetailRow(
                      'Total Price',
                      orderData['totalPrice']?.toString() ?? '-',
                    ),
                    const SizedBox(height: 12),
                    if ((orderData['selectedSize']?.toString().isNotEmpty ??
                            false) ||
                        (orderData['selectedColor']?.toString().isNotEmpty ??
                            false))
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Specifications',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (orderData['selectedSize']
                                  ?.toString()
                                  .isNotEmpty ??
                              false)
                            _buildDetailRow(
                              'Size',
                              orderData['selectedSize']!.toString(),
                            ),
                          if (orderData['selectedColor']
                                  ?.toString()
                                  .isNotEmpty ??
                              false)
                            _buildDetailRow(
                              'Color',
                              orderData['selectedColor']!.toString(),
                            ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    if (orderData['notes']?.toString().isNotEmpty ?? false)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Notes',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            orderData['notes'].toString(),
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    if (orderData['productData'] != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Product Details',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            orderData['productData'].toString(),
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    if (orderData['factoryName']?.toString().isNotEmpty ??
                        false)
                      _buildDetailRow(
                        'Factory',
                        orderData['factoryName'].toString(),
                      ),
                    if (orderData['factoryLocation']?.toString().isNotEmpty ??
                        false)
                      _buildDetailRow(
                        'Factory Location',
                        orderData['factoryLocation'].toString(),
                      ),
                    if (orderData['orderId']?.toString().isNotEmpty ?? false)
                      _buildDetailRow(
                        'Order ID',
                        orderData['orderId'].toString(),
                      ),
                    if (orderData['status'] == 'order_at_your_location' &&
                        orderData['isRemainingPaid'] != true) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.payment, color: Colors.white),
                          label: const Text(
                            'Pay Remaining',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(
                              context,
                              PaymentScreen.routeName,
                              arguments: {
                                'contract': {'order': orderData},
                                'isRemaining': true,
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (orderData['status'] == 'order_at_your_location' &&
                        orderData['isRemainingPaid'] == true) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(
                            Icons.check_circle_outline,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Confirm Delivery',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () async {
                            final token =
                                UserProfileStore.instance.authToken ?? '';
                            try {
                              await OrderApi.confirmDelivery(order.id, token);
                              if (context.mounted) {
                                Navigator.of(context).pop();
                                _loadOrders();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Delivery confirmed!'),
                                  ),
                                );
                              }
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Failed to confirm delivery'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Close'),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(color: Colors.black87, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
