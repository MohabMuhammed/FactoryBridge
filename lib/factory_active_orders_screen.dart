import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'widgets/role_aware_nav_bar.dart';
import 'api/production_order_api.dart';
import 'services/auto_refresh_route_aware.dart';
import 'services/safe_state_mixin.dart';
import 'models/production_order_model.dart';
import 'profile_data_store.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ─────────────────────────────────────────────────────────────────────────────
// ACTIVE ORDERS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class FactoryActiveOrdersScreen extends StatefulWidget {
  static const routeName = '/factory-active-orders';
  const FactoryActiveOrdersScreen({super.key});

  @override
  State<FactoryActiveOrdersScreen> createState() =>
      _FactoryActiveOrdersScreenState();
}

class _FactoryActiveOrdersScreenState extends State<FactoryActiveOrdersScreen>
    with AutoRefreshRouteAware, SafeStateMixin {
  List<ProductionOrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    safeSetState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      final orders = await ProductionOrderApi.getAcceptedOrders(token);
      safeSetState(
        () => _orders = orders
            .where(
              (o) =>
                  o.status != 'out_for_delivery' &&
                  o.status != 'order_at_your_location',
            )
            .toList(),
      );
    } catch (e) {
      safeSetState(() => _errorMessage = 'Failed to load orders: $e');
    } finally {
      safeSetState(() => _isLoading = false);
    }
  }

  @override
  void refreshOnResume() => _loadOrders();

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
                      onRefresh: _loadOrders,
                      child: _buildContent(),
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
            child: const RoleAwareNavBar(selectedIndex: 1),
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
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back, color: AppColors.navyBlue),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Active Orders',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 24,
                  color: AppColors.navyBlue,
                ),
              ),
              Text(
                'Manage your production orders',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 12,
                  color: AppColors.navyBlue.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadOrders,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 48,
              color: AppColors.primaryBlue.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            const Text(
              'No active orders',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppColors.navyBlue,
              ),
            ),
            const Text(
              'Orders accepted by brands will appear here',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 14,
                color: Colors.black45,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_orders.length} active order${_orders.length != 1 ? 's' : ''}',
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 16),
          ..._orders.map((order) => _buildOrderCard(order)),
        ],
      ),
    );
  }

  Widget _buildOrderCard(ProductionOrderModel order) {
    return GestureDetector(
      onTap: () => _showOrderDetails(order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: order.getStatusColor().withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.06),
              blurRadius: 12,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with brand and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.brandName ?? 'Brand',
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.navyBlue,
                        ),
                      ),
                      Text(
                        order.productName,
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 13,
                          color: AppColors.navyBlue.withValues(alpha: 0.7),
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
                    color: order.getStatusColor().withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: order.getStatusColor().withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    order.getStatusDisplay(),
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      color: order.getStatusColor(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Order details
            Row(
              children: [
                Expanded(
                  child: _detailItem(
                    Icons.shopping_cart,
                    'Quantity',
                    '${order.quantity} units',
                  ),
                ),
                Expanded(
                  child: _detailItem(
                    Icons.calendar_today,
                    'Created',
                    '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}',
                  ),
                ),
              ],
            ),
            if (order.dueDate != null) ...[
              const SizedBox(height: 8),
              _detailItem(
                Icons.access_time,
                'Due Date',
                '${order.dueDate!.day}/${order.dueDate!.month}/${order.dueDate!.year}',
              ),
            ],
            // Payment status
            // Deposit status
            if (order.isPaidByBrand) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, size: 14, color: Colors.green),
                    SizedBox(width: 6),
                    Text(
                      'Deposit Paid',
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9800).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFFF9800).withValues(alpha: 0.3),
                  ),
                ),
                child: const Text(
                  'Waiting for deposit payment',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 12,
                    color: Color(0xFFFF9800),
                  ),
                ),
              ),
            ],
            // Action button
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => _showOrderDetails(order),
                child: const Text(
                  'Manage Order',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.primaryBlue),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 10,
                color: Colors.black45,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: AppColors.navyBlue,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showOrderDetails(ProductionOrderModel order) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          _OrderDetailsBottomSheet(order: order, onStatusUpdated: _loadOrders),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ORDER DETAILS BOTTOM SHEET
// ─────────────────────────────────────────────────────────────────────────────

class _OrderDetailsBottomSheet extends StatefulWidget {
  final ProductionOrderModel order;
  final VoidCallback onStatusUpdated;

  const _OrderDetailsBottomSheet({
    required this.order,
    required this.onStatusUpdated,
  });

  @override
  State<_OrderDetailsBottomSheet> createState() =>
      _OrderDetailsBottomSheetState();
}

class _OrderDetailsBottomSheetState extends State<_OrderDetailsBottomSheet> {
  late String _selectedStatus;
  bool _isUpdating = false;
  List<String> _availableStatuses = [];

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.order.status;
    _loadAvailableStatuses();
  }

  Future<void> _loadAvailableStatuses() async {
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      _availableStatuses = (await ProductionOrderApi.getAvailableStatusOptions(
        widget.order.id,
        token,
      )).where((status) => status != 'order_at_your_location').toList();
    } catch (_) {
      // Fallback to default statuses
      _availableStatuses = _getDefaultStatuses();
    }
    setState(() {});
  }

  List<String> _getDefaultStatuses() {
    final current = widget.order.status;
    final available = <String>[];

    if (current == 'pending_payment') {
      if (widget.order.isPaidByBrand) {
        available.addAll(['in_progress', 'waiting_delivery']);
      }
    } else if (current == 'accepted') {
      available.addAll(['in_progress', 'waiting_delivery', 'out_for_delivery']);
    } else if (current == 'in_progress') {
      available.addAll(['waiting_delivery', 'out_for_delivery']);
    } else if (current == 'waiting_delivery') {
      available.addAll(['out_for_delivery']);
    } else if (current == 'out_for_delivery') {
      available.add('done');
    } else if (current == 'order_at_your_location') {
      available.add('done');
    }

    return available;
  }

  Future<void> _updateStatus() async {
    if (_selectedStatus == widget.order.status) {
      Navigator.pop(context);
      return;
    }

    setState(() => _isUpdating = true);
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      await ProductionOrderApi.updateOrderStatus(
        widget.order.id,
        _selectedStatus,
        token,
      );
      widget.onStatusUpdated();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order status updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _remindBrandDeposit() async {
    final token = UserProfileStore.instance.authToken ?? '';
    final brandUserId = widget.order.brandId ?? '';
    final productName = widget.order.productName;
    final factoryName =
        UserProfileStore.instance.current?.businessName ?? 'the factory';

    print('=== REMIND DEBUG ===');
    print('brandUserId: $brandUserId');
    print('productName: $productName');
    print('factoryName: $factoryName');

    if (brandUserId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not find brand info')),
      );
      return;
    }

    try {
      final res = await http.post(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/notifications',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'userId': brandUserId,
          'title': '⏰ Deposit Payment Reminder',
          'message':
              'Please complete your deposit payment for "$productName" from $factoryName to proceed with your order.',
          'type': 'system', // بدل 'reminder'
        }),
      );
      print('status: ${res.statusCode}');
      print('body: ${res.body}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res.statusCode == 201
                  ? 'Reminder sent!'
                  : 'Failed to send reminder',
            ),
            backgroundColor: res.statusCode == 201 ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to send reminder')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order Details',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: AppColors.navyBlue,
                        ),
                      ),
                      Text(
                        widget.order.brandName ?? 'Brand',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 14,
                          color: AppColors.navyBlue.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Product info
              _infoSection('Product Information', [
                _infoRow('Product', widget.order.productName),
                _infoRow('Quantity', '${widget.order.quantity} units'),
                _infoRow(
                  'Created',
                  '${widget.order.createdAt.day}/${widget.order.createdAt.month}/${widget.order.createdAt.year}',
                ),
                if (widget.order.dueDate != null)
                  _infoRow(
                    'Due Date',
                    '${widget.order.dueDate!.day}/${widget.order.dueDate!.month}/${widget.order.dueDate!.year}',
                  ),
              ]),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: widget.order.isPaidByBrand
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.order.isPaidByBrand
                        ? Colors.green.shade200
                        : Colors.orange.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.order.isPaidByBrand
                          ? Icons.check_circle
                          : Icons.hourglass_empty,
                      color: widget.order.isPaidByBrand
                          ? Colors.green
                          : Colors.orange,
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.order.isPaidByBrand
                              ? 'Deposit Paid ✅'
                              : 'Deposit Pending',
                          style: TextStyle(
                            fontFamily: 'Crimson',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: widget.order.isPaidByBrand
                                ? Colors.green.shade700
                                : Colors.orange.shade700,
                          ),
                        ),
                        if (widget.order.isPaidByBrand)
                          const Text(
                            'You can start production now',
                            style: TextStyle(
                              fontFamily: 'Crimson',
                              fontSize: 12,
                              color: Colors.black45,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Status update section
              _infoSection('Update Status', []),
              const SizedBox(height: 12),
              _buildStatusOptions(),
              const SizedBox(height: 24),
              // Specifications
              if (widget.order.specifications != null) ...[
                _infoSection('Specifications', [
                  Text(
                    widget.order.specifications!,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
              ],
              // Notes
              if (widget.order.notes != null) ...[
                _infoSection('Notes', [
                  Text(
                    widget.order.notes!,
                    style: const TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
              ],

              // Action buttons
              if (!widget.order.isPaidByBrand) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(
                      Icons.notifications_outlined,
                      size: 16,
                      color: Colors.orange,
                    ),
                    label: const Text(
                      'Remind Brand to Pay Deposit',
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 14,
                        color: Colors.orange,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.orange),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _remindBrandDeposit,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: _isUpdating ? null : _updateStatus,
                      child: _isUpdating
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Update Status',
                              style: TextStyle(
                                fontFamily: 'Crimson',
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.primaryBlue),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Close',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusOptions() {
    final options = _availableStatuses.isEmpty
        ? _getDefaultStatuses()
        : _availableStatuses;

    if (options.isEmpty) {
      return const Text(
        'No status options available for this order',
        style: TextStyle(fontFamily: 'Crimson', color: Colors.black45),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((status) {
        final isSelected = _selectedStatus == status;
        return ChoiceChip(
          label: Text(
            _getStatusDisplayName(status),
            style: TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.navyBlue,
            ),
          ),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) {
              setState(() => _selectedStatus = status);
            }
          },
          backgroundColor: Colors.white,
          selectedColor: AppColors.primaryBlue,
          side: BorderSide(
            color: isSelected
                ? AppColors.primaryBlue
                : AppColors.primaryBlue.withValues(alpha: 0.3),
          ),
        );
      }).toList(),
    );
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case 'pending_payment':
        return 'Pending Payment';
      case 'in_progress':
        return 'In Progress';
      case 'waiting_delivery':
        return 'Waiting Delivery';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'order_at_your_location':
        return 'Delivered';
      case 'delivered':
        return 'Delivered';
      case 'done':
        return 'Done';
      default:
        return status;
    }
  }

  Widget _infoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: AppColors.navyBlue,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 14,
              color: Colors.black45,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Crimson',
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppColors.navyBlue,
            ),
          ),
        ],
      ),
    );
  }
}
