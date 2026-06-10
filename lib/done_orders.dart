import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'widgets/role_aware_nav_bar.dart';
import 'api/production_order_api.dart';
import 'services/auto_refresh_route_aware.dart';
import 'services/safe_state_mixin.dart';
import 'models/production_order_model.dart';
import 'profile_data_store.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DONE ORDERS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class DoneOrdersScreen extends StatefulWidget {
  static const routeName = '/done-orders';
  final int initialTabIndex;
  final String? highlightOrderId;
  const DoneOrdersScreen({
    super.key,
    this.initialTabIndex = 0,
    this.highlightOrderId,
  });

  @override
  State<DoneOrdersScreen> createState() => _DoneOrdersScreenState();
}

class _DoneOrdersScreenState extends State<DoneOrdersScreen>
    with SingleTickerProviderStateMixin, AutoRefreshRouteAware, SafeStateMixin {
  late TabController _tabController;
  List<ProductionOrderModel> _deliveringOrders = [];
  List<ProductionOrderModel> _completedOrders = [];
  String? _highlightedOrderId;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    _highlightedOrderId = widget.highlightOrderId;
    if (_highlightedOrderId != null) {
      Future.delayed(const Duration(seconds: 3), () {
        safeSetState(() => _highlightedOrderId = null);
      });
    }
    _loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    safeSetState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final token = UserProfileStore.instance.authToken ?? '';
      final delivering = await ProductionOrderApi.getDeliveringOrders(token);
      final completed = await ProductionOrderApi.getCompletedOrders(token);
      safeSetState(() {
        _deliveringOrders = delivering;
        _completedOrders = completed;
      });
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
                  TabBar(
                    controller: _tabController,
                    labelColor: AppColors.primaryBlue,
                    unselectedLabelColor: AppColors.navyBlue.withValues(
                      alpha: 0.5,
                    ),
                    indicatorColor: AppColors.primaryBlue,
                    labelStyle: const TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    tabs: [
                      Tab(text: 'In Delivery (${_deliveringOrders.length})'),
                      Tab(text: 'Completed (${_completedOrders.length})'),
                    ],
                  ),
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
                'Orders in Progress',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                  fontSize: 24,
                  color: AppColors.navyBlue,
                ),
              ),
              Text(
                'Delivery & completion tracking',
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

    return TabBarView(
      controller: _tabController,
      children: [_buildDeliveringOrdersList(), _buildCompletedOrdersList()],
    );
  }

  Widget _buildDeliveringOrdersList() {
    if (_deliveringOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_shipping_outlined,
              size: 48,
              color: AppColors.primaryBlue.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            const Text(
              'No orders in delivery',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppColors.navyBlue,
              ),
            ),
            const Text(
              'Orders will appear here when marked for delivery',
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
        children: _deliveringOrders
            .map((order) => _buildOrderCard(order, isCompleted: false))
            .toList(),
      ),
    );
  }

  Widget _buildCompletedOrdersList() {
    if (_completedOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 48,
              color: AppColors.primaryBlue.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            const Text(
              'No completed orders',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppColors.navyBlue,
              ),
            ),
            const Text(
              'Completed orders will appear here',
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
        children: _completedOrders
            .map((order) => _buildOrderCard(order, isCompleted: true))
            .toList(),
      ),
    );
  }

  Widget _buildOrderCard(
    ProductionOrderModel order, {
    required bool isCompleted,
  }) {
    final isHighlighted = order.id == _highlightedOrderId;
    return GestureDetector(
      onTap: isCompleted ? null : () => _showOrderUpdateSheet(order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isHighlighted
              ? AppColors.primaryBlue.withValues(alpha: 0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isHighlighted
                ? AppColors.primaryBlue
                : order.getStatusColor().withValues(alpha: 0.3),
            width: isHighlighted ? 2.4 : 1.5,
          ),
          boxShadow: isHighlighted
              ? [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const [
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
            // Header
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
            // Details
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
            // Action button for delivering orders
            if (!isCompleted) ...[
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
                  onPressed: () => _showOrderUpdateSheet(order),
                  child: const Text(
                    'Update Status',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ] else
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Order completed and closed',
                      style: TextStyle(
                        fontFamily: 'Crimson',
                        fontSize: 13,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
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

  Future<void> _showOrderUpdateSheet(ProductionOrderModel order) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          _OrderUpdateBottomSheet(order: order, onStatusUpdated: _loadOrders),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ORDER UPDATE BOTTOM SHEET
// ─────────────────────────────────────────────────────────────────────────────

class _OrderUpdateBottomSheet extends StatefulWidget {
  final ProductionOrderModel order;
  final VoidCallback onStatusUpdated;

  const _OrderUpdateBottomSheet({
    required this.order,
    required this.onStatusUpdated,
  });

  @override
  State<_OrderUpdateBottomSheet> createState() =>
      _OrderUpdateBottomSheetState();
}

class _OrderUpdateBottomSheetState extends State<_OrderUpdateBottomSheet> {
  late String _selectedStatus;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.order.status;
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

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.4,
      maxChildSize: 0.9,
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
                        'Update Order Status',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: AppColors.navyBlue,
                        ),
                      ),
                      Text(
                        widget.order.productName,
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
              const SizedBox(height: 20),
              // Current status
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.order.getStatusColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.order.getStatusColor().withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: widget.order.getStatusColor()),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Current Status',
                            style: TextStyle(
                              fontFamily: 'Crimson',
                              fontSize: 12,
                              color: Colors.black45,
                            ),
                          ),
                          Text(
                            widget.order.getStatusDisplay(),
                            style: TextStyle(
                              fontFamily: 'Crimson',
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: widget.order.getStatusColor(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Status options
              _buildStatusOptions(),
              const SizedBox(height: 30),
              // Action buttons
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
                              'Confirm Update',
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
                        'Cancel',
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
    List<String> options = [];

    if (widget.order.status == 'out_for_delivery') {
      options = ['done'];
    } else if (widget.order.status == 'delivered') {
      options = ['done'];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select New Status',
          style: TextStyle(
            fontFamily: 'Crimson',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: AppColors.navyBlue,
          ),
        ),
        const SizedBox(height: 12),
        if (options.isEmpty)
          const Text(
            'No further status updates available for this order',
            style: TextStyle(fontFamily: 'Crimson', color: Colors.black45),
          )
        else
          Wrap(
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
          ),
      ],
    );
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case 'delivered':
        return 'Delivered';
      case 'done':
        return 'Completed & Close';
      default:
        return status;
    }
  }
}
