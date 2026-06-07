import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constants/colors.dart';
import 'api/api_config.dart';

class AdminDashboardScreen extends StatefulWidget {
  static const routeName = '/admin-dashboard';
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _factories = [];
  List<Map<String, dynamic>> _brands = [];

  bool _loadingUsers = true;
  bool _loadingFactories = true;
  bool _loadingBrands = true;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<Map<String, dynamic>> get _filteredUsers => _users
      .where((u) =>
          (u['name'] ?? '').toLowerCase().contains(_searchQuery) ||
          (u['email'] ?? '').toLowerCase().contains(_searchQuery) ||
          (u['role'] ?? '').toLowerCase().contains(_searchQuery))
      .toList();

  List<Map<String, dynamic>> get _filteredFactories => _factories
      .where((f) =>
          (f['factoryName'] ?? '').toLowerCase().contains(_searchQuery) ||
          (f['location'] ?? '').toLowerCase().contains(_searchQuery) ||
          (f['productCategories'] ?? '').toLowerCase().contains(_searchQuery))
      .toList();

  List<Map<String, dynamic>> get _filteredBrands => _brands
      .where((b) =>
          (b['brandName'] ?? '').toLowerCase().contains(_searchQuery) ||
          (b['location'] ?? '').toLowerCase().contains(_searchQuery) ||
          (b['productCategories'] ?? '').toLowerCase().contains(_searchQuery))
      .toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    _loadUsers();
    _loadFactories();
    _loadBrands();
  }

  Future<void> _loadUsers() async {
    setState(() => _loadingUsers = true);
    try {
      final res = await http.get(apiUri('auth/admin/users'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        setState(() => _users = List<Map<String, dynamic>>.from(body['data'] ?? []));
      }
    } catch (_) {}
    setState(() => _loadingUsers = false);
  }

  Future<void> _loadFactories() async {
    setState(() => _loadingFactories = true);
    try {
      final res = await http.get(apiUri('factory/admin/all'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        setState(() => _factories = List<Map<String, dynamic>>.from(body['data'] ?? []));
      }
    } catch (_) {}
    setState(() => _loadingFactories = false);
  }

  Future<void> _loadBrands() async {
    setState(() => _loadingBrands = true);
    try {
      final res = await http.get(apiUri('brand/admin/all'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        setState(() => _brands = List<Map<String, dynamic>>.from(body['data'] ?? []));
      }
    } catch (_) {}
    setState(() => _loadingBrands = false);
  }

  Future<void> _deleteUser(String userId) async {
    final confirm = await _showConfirmDialog('Delete User', 'Are you sure you want to delete this user?');
    if (!confirm) return;
    try {
      await http.delete(apiUri('auth/admin/users/$userId'));
      _loadUsers();
    } catch (_) {}
  }

  Future<void> _deleteFactory(String factoryId) async {
    final confirm = await _showConfirmDialog('Delete Factory', 'Are you sure you want to delete this factory?');
    if (!confirm) return;
    try {
      await http.delete(apiUri('factory/admin/$factoryId'));
      _loadFactories();
    } catch (_) {}
  }

  Future<void> _deleteBrand(String brandId) async {
    final confirm = await _showConfirmDialog('Delete Brand', 'Are you sure you want to delete this brand?');
    if (!confirm) return;
    try {
      await http.delete(apiUri('brand/admin/$brandId'));
      _loadBrands();
    } catch (_) {}
  }

  Future<bool> _showConfirmDialog(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(title, style: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700)),
            content: Text(message, style: const TextStyle(fontFamily: 'Crimson', fontSize: 16)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ??
        false;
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
          style: TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 22, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadAll,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accentBeige,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 15),
          tabs: [
            Tab(text: 'Users (${_users.length})'),
            Tab(text: 'Factories (${_factories.length})'),
            Tab(text: 'Brands (${_brands.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.navyBlue.withValues(alpha: 0.05),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    _statChip('👤 Users', _users.length, Colors.blue),
                    const SizedBox(width: 10),
                    _statChip('🏭 Factories', _factories.length, Colors.green),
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
                      BoxShadow(color: Color.fromRGBO(0,0,0,0.08), blurRadius: 8, offset: Offset(0,2)),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v.toLowerCase().trim()),
                    decoration: InputDecoration(
                      hintText: 'Search by name, email, location...',
                      hintStyle: const TextStyle(fontFamily: 'Crimson', fontSize: 14, color: Colors.black38),
                      prefixIcon: const Icon(Icons.search, color: Colors.black38, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18, color: Colors.black38),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildUsersList(),
                _buildFactoriesList(),
                _buildBrandsList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
            Text('$count', style: TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 24, color: color)),
            Text(label, style: TextStyle(fontFamily: 'Crimson', fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersList() {
    if (_loadingUsers) return const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue));
    final list = _filteredUsers;
    if (list.isEmpty) return Center(child: Text(_searchQuery.isEmpty ? 'No users found.' : 'No results for "$_searchQuery"', style: const TextStyle(fontFamily: 'Crimson', fontSize: 16, color: Colors.black45)));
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
            boxShadow: const [BoxShadow(color: Color.fromRGBO(0,0,0,0.06), blurRadius: 8, offset: Offset(0,2))],
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: role == 'factory' ? Colors.green.shade100 : Colors.purple.shade100,
                child: Icon(role == 'factory' ? Icons.factory : Icons.storefront,
                    color: role == 'factory' ? Colors.green : Colors.purple, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user['name'] ?? '', style: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.navyBlue)),
                    Text(user['email'] ?? '', style: const TextStyle(fontFamily: 'Crimson', fontSize: 13, color: Colors.black54)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: role == 'factory' ? Colors.green.shade50 : Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(role, style: TextStyle(fontFamily: 'Crimson', fontSize: 12,
                    color: role == 'factory' ? Colors.green.shade700 : Colors.purple.shade700, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => _deleteUser(user['_id'])),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFactoriesList() {
    if (_loadingFactories) return const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue));
    final list = _filteredFactories;
    if (list.isEmpty) return Center(child: Text(_searchQuery.isEmpty ? 'No factories found.' : 'No results for "$_searchQuery"', style: const TextStyle(fontFamily: 'Crimson', fontSize: 16, color: Colors.black45)));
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
            boxShadow: const [BoxShadow(color: Color.fromRGBO(0,0,0,0.06), blurRadius: 8, offset: Offset(0,2))],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.green.shade50,
                backgroundImage: f['logo'] != null && f['logo'].toString().isNotEmpty ? NetworkImage(f['logo']) : null,
                child: f['logo'] == null || f['logo'].toString().isEmpty ? const Icon(Icons.factory, color: Colors.green, size: 22) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f['factoryName'] ?? '', style: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.navyBlue)),
                    Text(f['location'] ?? '', style: const TextStyle(fontFamily: 'Crimson', fontSize: 13, color: Colors.black54)),
                    Text(f['productCategories'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Crimson', fontSize: 12, color: Colors.black38)),
                  ],
                ),
              ),
              IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => _deleteFactory(f['_id'])),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBrandsList() {
    if (_loadingBrands) return const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue));
    final list = _filteredBrands;
    if (list.isEmpty) return Center(child: Text(_searchQuery.isEmpty ? 'No brands found.' : 'No results for "$_searchQuery"', style: const TextStyle(fontFamily: 'Crimson', fontSize: 16, color: Colors.black45)));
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
            boxShadow: const [BoxShadow(color: Color.fromRGBO(0,0,0,0.06), blurRadius: 8, offset: Offset(0,2))],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.purple.shade50,
                backgroundImage: b['logo'] != null && b['logo'].toString().isNotEmpty ? NetworkImage(b['logo']) : null,
                child: b['logo'] == null || b['logo'].toString().isEmpty ? const Icon(Icons.storefront, color: Colors.purple, size: 22) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b['brandName'] ?? '', style: const TextStyle(fontFamily: 'Crimson', fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.navyBlue)),
                    Text(b['location'] ?? '', style: const TextStyle(fontFamily: 'Crimson', fontSize: 13, color: Colors.black54)),
                    Text(b['productCategories'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Crimson', fontSize: 12, color: Colors.black38)),
                  ],
                ),
              ),
              IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => _deleteBrand(b['_id'])),
            ],
          ),
        );
      },
    );
  }
}