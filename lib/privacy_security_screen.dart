import 'package:flutter/material.dart';
import '../api/privacy_api.dart';
import 'profile_data_store.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';
import 'dart:typed_data';
import 'services/safe_state_mixin.dart';

class PrivacySecurityScreen extends StatefulWidget {
  static const routeName = '/privacy-security';
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen>
    with SafeStateMixin {
  static const _navy = Color(0xFF081B36);
  static const _beige = Color(0xFFE8D8C4);

  bool _isLoading = true;
  bool _isEmailVerified = false;
  bool _hideContactInfo = false;
  String _profileVisibility = 'Everyone';
  String _whoCanContact = 'Everyone';

  PrivacyApi? _api;

  @override
  void initState() {
    super.initState();
    _initAndLoad().then((_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final args = ModalRoute.of(context)?.settings.arguments;
        if (args is Map && args['openReport'] == true) {
          _showReportDialog();
        }
      });
    });
  }

  Future<void> _initAndLoad() async {
    final token = UserProfileStore.instance.authToken ?? '';
    _api = PrivacyApi(token);
    await _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        _api!.getEmailVerificationStatus(),
        _api!.getPrivacySettings(),
      ]);
      final emailData = results[0] as Map<String, dynamic>;
      final privacyData = results[1] as Map<String, dynamic>;
      if (mounted) {
        safeSetState(() {
          _isEmailVerified = emailData['isEmailVerified'] ?? false;
          _hideContactInfo = privacyData['hideContactInfo'] ?? false;
          _profileVisibility = privacyData['profileVisibility'] ?? 'Everyone';
          _whoCanContact = privacyData['whoCanContact'] ?? 'Everyone';
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) safeSetState(() => _isLoading = false);
    }
  }

  Future<void> _toggleHideContact(bool val) async {
    safeSetState(() => _hideContactInfo = val);
    await _api!.updatePrivacySettings(hideContactInfo: val);
  }

  Future<void> _changeVisibility(String field) async {
    final options = ['Everyone', 'Contacts', 'Nobody'];
    final current = field == 'profile' ? _profileVisibility : _whoCanContact;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          ...options.map(
            (opt) => ListTile(
              title: Text(
                opt,
                style: const TextStyle(fontFamily: 'Crimson', fontSize: 16),
              ),
              trailing: opt == current
                  ? const Icon(Icons.check_rounded, color: _navy)
                  : null,
              onTap: () => Navigator.pop(context, opt),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
    if (chosen == null || chosen == current) return;
    safeSetState(() {
      if (field == 'profile')
        _profileVisibility = chosen;
      else
        _whoCanContact = chosen;
    });
    await _api!.updatePrivacySettings(
      profileVisibility: field == 'profile' ? chosen : null,
      whoCanContact: field == 'contact' ? chosen : null,
    );
  }

  Future<void> _sendVerificationEmail() async {
    final res = await _api!.sendVerificationEmail();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Email sent')));
  }

  Future<void> _showLoginActivity() async {
    final sessions = await _api!.getLoginActivity();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Login Activity',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
          ),
          Expanded(
            child: sessions.isEmpty
                ? const Center(child: Text('No sessions found'))
                : ListView.separated(
                    itemCount: sessions.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final s = sessions[i];
                      return ListTile(
                        leading: const Icon(
                          Icons.devices_outlined,
                          color: _navy,
                        ),
                        title: Text(
                          s['device'] ?? 'Unknown',
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          s['ip'] ?? '',
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        trailing: Text(
                          _formatDate(s['loginAt']),
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _orderLabel(Map<String, dynamic> o) {
    final product = o['productType'] ?? o['productName'] ?? 'Order';
    final qty = o['quantity']?.toString() ?? '';
    final rawDate = o['deliveryDate']?.toString() ?? '';
    String date = '';
    if (rawDate.isNotEmpty) {
      try {
        final dt = DateTime.parse(rawDate);
        date = '${dt.day}/${dt.month}/${dt.year}';
      } catch (_) {}
    }
    final parts = [
      product,
      if (qty.isNotEmpty) '$qty units',
      if (date.isNotEmpty) date,
    ];
    return parts.join(' · ');
  }

  Future<void> _showReportDialog() async {
    final role = UserProfileStore.instance.current?.userType ?? 'brand';
    final descCtrl = TextEditingController();

    String? _selectedReason;
    Map<String, dynamic>? _selectedFactory;
    Map<String, dynamic>? _selectedOrder;
    List<Map<String, dynamic>> _factories = [];
    List<Map<String, dynamic>> _orders = [];
    String? _screenshotPath;
    Uint8List? _screenshotBytes;
    bool _uploadingScreenshot = false;
    bool _loadingFactories = true;
    bool _loadingOrders = false;

    final token = UserProfileStore.instance.authToken ?? '';

    try {
      final uri = Uri.parse(
        role == 'factory'
            ? 'https://factorybridge-backend-production-5b48.up.railway.app/api/brand/search-brands?q='
            : 'https://factorybridge-backend-production-5b48.up.railway.app/api/factory/search-factories?q=',
      );
      final res = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        _factories = data
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
    } catch (_) {}
    _loadingFactories = false;

    final reasons = role == 'factory'
        ? [
            'Payment Delay',
            'Order Cancellation',
            'Unresponsive Brand',
            'False Information',
            'Fraud / Scam',
            'Other',
          ]
        : [
            'Fraud / Scam',
            'Payment Issue',
            'Product Quality',
            'Delivery Problem',
            'Contract Violation',
            'Other',
          ];

    final orderReasons = role == 'factory'
        ? ['Payment Delay', 'Order Cancellation']
        : [
            'Payment Issue',
            'Product Quality',
            'Delivery Problem',
            'Contract Violation',
          ];

    final needsFactory = role == 'factory'
        ? [
            'Payment Delay',
            'Order Cancellation',
            'Unresponsive Brand',
            'False Information',
            'Fraud / Scam',
          ]
        : [
            'Fraud / Scam',
            'Payment Issue',
            'Product Quality',
            'Delivery Problem',
            'Contract Violation',
          ];

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          final bool showFactory = needsFactory.contains(_selectedReason);
          final bool showOrder = orderReasons.contains(_selectedReason);
          final bool showScreenshot = needsFactory.contains(_selectedReason);
          final bool isOther = _selectedReason == 'Other';

          final bool factoryMissing = showFactory && _selectedFactory == null;
          final bool orderMissing = showOrder && _selectedOrder == null;
          final bool screenshotMissing =
              showScreenshot && _screenshotPath == null;

          Future<void> fetchOrders(String selectedId) async {
            setStateDialog(() {
              _loadingOrders = true;
              _orders = [];
              _selectedOrder = null;
            });
            try {
              final url = role == 'factory'
                  ? 'https://factorybridge-backend-production-5b48.up.railway.app/api/orders/factory-orders?brandId=$selectedId'
                  : 'https://factorybridge-backend-production-5b48.up.railway.app/api/orders/my-orders?factoryId=$selectedId';
              final res = await http.get(
                Uri.parse(url),
                headers: {'Authorization': 'Bearer $token'},
              );

              if (res.statusCode == 200) {
                final body = jsonDecode(res.body);
                _orders = List<Map<String, dynamic>>.from(
                  body['data'] ?? body ?? [],
                );
              }
            } catch (_) {}
            setStateDialog(() => _loadingOrders = false);
          }

          Future<void> pickScreenshot() async {
            final picker = ImagePicker();
            final picked = await picker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 80,
            );
            if (picked == null) return;
            setStateDialog(() => _uploadingScreenshot = true);
            try {
              final bytes = await picked.readAsBytes();
              final request = http.MultipartRequest(
                'POST',
                Uri.parse(
                  'https://factorybridge-backend-production-5b48.up.railway.app/api/privacy/upload-screenshot',
                ),
              );
              request.headers['Authorization'] = 'Bearer $token';
              request.files.add(
                http.MultipartFile.fromBytes(
                  'file',
                  bytes,
                  filename: picked.name,
                  contentType: MediaType('image', 'jpeg'),
                ),
              );
              final uploadRes = await request.send();
              final uploadBody = jsonDecode(
                await uploadRes.stream.bytesToString(),
              );
              setStateDialog(() {
                _screenshotPath = uploadBody['url'] as String?;
                _screenshotBytes = bytes;
                _uploadingScreenshot = false;
              });
            } catch (_) {
              setStateDialog(() => _uploadingScreenshot = false);
            }
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(Icons.flag_rounded, color: Colors.orange, size: 22),
                SizedBox(width: 8),
                Text(
                  'Report a Problem',
                  style: TextStyle(
                    fontFamily: 'Crimson',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Reason ──
                  DropdownButtonFormField<String>(
                    value: _selectedReason,
                    decoration: const InputDecoration(
                      labelText: 'Reason *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.report_outlined),
                    ),
                    items: reasons
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text(
                              r,
                              style: const TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 14,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setStateDialog(() {
                      _selectedReason = v;
                      _selectedFactory = null;
                      _selectedOrder = null;
                      _orders = [];
                      _screenshotPath = null;
                      _screenshotBytes = null;
                    }),
                  ),

                  // ── Factory dropdown ──
                  if (showFactory) ...[
                    const SizedBox(height: 12),
                    _loadingFactories
                        ? const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : DropdownButtonFormField<Map<String, dynamic>>(
                            value: _selectedFactory,
                            decoration: InputDecoration(
                              labelText: role == 'factory'
                                  ? 'Brand Name *'
                                  : 'Factory Name *',

                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.factory_outlined),
                              enabledBorder: factoryMissing
                                  ? OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.red.shade300,
                                      ),
                                    )
                                  : const OutlineInputBorder(),
                              helperText: factoryMissing
                                  ? 'Please select a factory'
                                  : null,
                              helperStyle: const TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 11,
                                color: Colors.red,
                              ),
                            ),
                            isExpanded: true,
                            items: _factories
                                .map(
                                  (f) => DropdownMenuItem(
                                    value: f,
                                    child: Text(
                                      role == 'factory'
                                          ? (f['brandName']?.toString() ??
                                                f['name']?.toString() ??
                                                'Brand')
                                          : (f['factoryName']?.toString() ??
                                                f['name']?.toString() ??
                                                'Factory'),
                                      style: const TextStyle(
                                        fontFamily: 'Crimson',
                                        fontSize: 14,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (f) {
                              setStateDialog(() => _selectedFactory = f);
                              if (f != null) {
                                final id =
                                    f['_id']?.toString() ??
                                    f['id']?.toString() ??
                                    '';

                                if (id.isNotEmpty) fetchOrders(id);
                              }
                            },
                          ),
                  ],

                  // ── Related Order ──
                  if (showOrder) ...[
                    const SizedBox(height: 12),
                    _loadingOrders
                        ? const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : DropdownButtonFormField<Map<String, dynamic>>(
                            value: _selectedOrder,
                            decoration: InputDecoration(
                              labelText: 'Related Order *',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.receipt_outlined),
                              enabledBorder: orderMissing
                                  ? OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.red.shade300,
                                      ),
                                    )
                                  : const OutlineInputBorder(),
                              helperText: _selectedFactory == null
                                  ? 'Select a factory first'
                                  : orderMissing
                                  ? 'Please select the related order'
                                  : null,
                              helperStyle: TextStyle(
                                fontFamily: 'Crimson',
                                fontSize: 11,
                                color: _selectedFactory == null
                                    ? Colors.grey
                                    : Colors.red,
                              ),
                            ),
                            isExpanded: true,
                            items: _orders.isEmpty
                                ? [
                                    const DropdownMenuItem(
                                      value: null,
                                      child: Text(
                                        'No orders found',
                                        style: TextStyle(
                                          fontFamily: 'Crimson',
                                          fontSize: 13,
                                          color: Colors.black45,
                                        ),
                                      ),
                                    ),
                                  ]
                                : _orders
                                      .map(
                                        (o) => DropdownMenuItem(
                                          value: o,
                                          child: Text(
                                            _orderLabel(o),
                                            style: const TextStyle(
                                              fontFamily: 'Crimson',
                                              fontSize: 13,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                            onChanged: _selectedFactory == null
                                ? null
                                : (v) =>
                                      setStateDialog(() => _selectedOrder = v),
                          ),
                  ],

                  // ── Screenshot ──
                  if (showScreenshot) ...[
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _uploadingScreenshot ? null : pickScreenshot,
                      child: Container(
                        width: double.infinity,
                        height: _screenshotBytes != null ? 160 : 80,
                        decoration: BoxDecoration(
                          color: screenshotMissing
                              ? Colors.red.shade50
                              : const Color(0xFFF5F0EA),
                          border: Border.all(
                            color: screenshotMissing
                                ? Colors.red.shade300
                                : const Color(0xFFCBBDA8),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: _uploadingScreenshot
                            ? const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : _screenshotBytes != null
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(9),
                                    child: Image.memory(
                                      _screenshotBytes!,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: GestureDetector(
                                      onTap: () => setStateDialog(() {
                                        _screenshotBytes = null;
                                        _screenshotPath = null;
                                      }),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(4),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_outlined,
                                    size: 28,
                                    color: screenshotMissing
                                        ? Colors.red.shade400
                                        : const Color(0xFF081B36),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    screenshotMissing
                                        ? 'Screenshot is required *'
                                        : 'Add Screenshot *',
                                    style: TextStyle(
                                      fontFamily: 'Crimson',
                                      fontSize: 13,
                                      color: screenshotMissing
                                          ? Colors.red.shade400
                                          : const Color(0xFF081B36),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],

                  // ── Description ──
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: isOther
                          ? 'Description *'
                          : 'Description (optional)',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.description_outlined),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: _navy),
                onPressed: () async {
                  if (_selectedReason == null) return;

                  bool hasError = false;
                  if (showFactory && _selectedFactory == null) hasError = true;
                  if (showOrder && _selectedOrder == null) hasError = true;
                  if (showScreenshot && _screenshotPath == null)
                    hasError = true;
                  if (isOther && descCtrl.text.trim().isEmpty) hasError = true;

                  if (hasError) {
                    setStateDialog(() {});
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text('Please fill all required fields'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  Navigator.pop(ctx);

                  final factoryName = role == 'factory'
                      ? ''
                      : (_selectedFactory?['factoryName']?.toString() ??
                            _selectedFactory?['name']?.toString() ??
                            '');

                  final brandName = role == 'factory'
                      ? (_selectedFactory?['brandName']?.toString() ??
                            _selectedFactory?['name']?.toString() ??
                            '')
                      : '';

                  final result = await _api!.reportProblem(
                    reason: _selectedReason!,
                    description: descCtrl.text.trim(),
                    factoryName: factoryName,
                    brandName: brandName,
                    orderId: _selectedOrder?['_id']?.toString() ?? '',
                    screenshotUrl: _screenshotPath ?? '',
                  );
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(result['message'] ?? 'Report submitted'),
                    ),
                  );
                },
                child: const Text(
                  'Submit',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showBlockUsersScreen() async {
    final blocked = await _api!.getBlockedUsers();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Blocked Users',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
          ),
          Expanded(
            child: blocked.isEmpty
                ? const Center(child: Text('No blocked users'))
                : ListView.separated(
                    itemCount: blocked.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final u = blocked[i];
                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: _navy,
                          child: Icon(Icons.person, color: _beige, size: 18),
                        ),
                        title: Text(
                          u['name'] ?? '',
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          u['email'] ?? '',
                          style: const TextStyle(
                            fontFamily: 'Crimson',
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        trailing: TextButton(
                          onPressed: () async {
                            await _api!.unblockUser(u['_id']);
                            if (!mounted) return;
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('User unblocked')),
                            );
                          },
                          child: const Text(
                            'Unblock',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to permanently delete your account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await _api!.deleteAccount();
              await UserProfileStore.instance.clearSession();
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (_) => false,
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? raw) {
    if (raw == null) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0E8DE),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: _navy))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 16, top: 12),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: Color(0x26081B36),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                          color: _navy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_navy, Color(0xFF122A50)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33081B36),
                          blurRadius: 12,
                          offset: Offset(0, 4),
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
                                'Your security is\nour priority',
                                style: TextStyle(
                                  fontFamily: 'Crimson',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 24,
                                  color: _beige,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Manage your privacy settings\nand keep your account secure.',
                                style: TextStyle(
                                  fontFamily: 'Crimson',
                                  fontSize: 13,
                                  color: _beige.withValues(alpha: 0.75),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: Color(0x26E8D8C4),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            size: 36,
                            color: _beige,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle(
                            'Account Security',
                            Icons.lock_rounded,
                          ),
                          _buildBox([
                            _buildItem(
                              icon: Icons.lock_outline,
                              title: 'Change Password',
                              subtitle: 'Update your password regularly',
                              onTap: () => Navigator.pushNamed(
                                context,
                                '/change-password',
                              ),
                            ),
                            _buildItem(
                              icon: Icons.mark_email_read_outlined,
                              title: 'Email Verification',
                              subtitle: _isEmailVerified
                                  ? 'Your email is verified'
                                  : 'Tap to verify your email',
                              trailing: _isEmailVerified
                                  ? _buildBadge('Verified', Colors.green)
                                  : _buildBadge('Unverified', Colors.orange),
                              onTap: _isEmailVerified
                                  ? null
                                  : _sendVerificationEmail,
                            ),
                            _buildItem(
                              icon: Icons.devices_outlined,
                              title: 'Login Activity',
                              subtitle: 'See your recent login sessions',
                              onTap: _showLoginActivity,
                            ),
                            _buildItem(
                              icon: Icons.delete_forever_rounded,
                              title: 'Delete Account',
                              subtitle: 'Permanently delete your account',
                              onTap: _confirmDeleteAccount,
                              isLast: true,
                              isDanger: true,
                            ),
                          ]),
                          _buildSectionTitle(
                            'Privacy',
                            Icons.visibility_outlined,
                          ),
                          _buildBox([
                            _buildItem(
                              icon: Icons.person_outline,
                              title: 'Profile Visibility',
                              subtitle: 'Control who can see your profile',
                              trailing: _buildChip(_profileVisibility),
                              onTap: () => _changeVisibility('profile'),
                            ),
                            _buildItem(
                              icon: Icons.contacts_outlined,
                              title: 'Hide Contact Information',
                              subtitle: 'Hide your email and phone number',
                              trailing: Switch(
                                value: _hideContactInfo,
                                onChanged: _toggleHideContact,
                                activeColor: _navy,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                            _buildItem(
                              icon: Icons.forum_outlined,
                              title: 'Who Can Contact You',
                              subtitle: 'Manage who can message you',
                              trailing: _buildChip(_whoCanContact),
                              onTap: () => _changeVisibility('contact'),
                              isLast: true,
                            ),
                          ]),
                          _buildSectionTitle(
                            'Data Protection',
                            Icons.security_rounded,
                          ),
                          _buildBox([
                            _buildItem(
                              icon: Icons.storage_outlined,
                              title: 'Secure Data Storage',
                              subtitle:
                                  'Your data is encrypted and securely stored',
                              trailing: _buildBadge(
                                'Protected',
                                Colors.green,
                                icon: Icons.verified_user_rounded,
                              ),
                              isLast: true,
                            ),
                          ]),
                          _buildSectionTitle(
                            'Safety',
                            Icons.health_and_safety_outlined,
                          ),
                          _buildBox([
                            _buildItem(
                              icon: Icons.block_rounded,
                              title: 'Block Users',
                              subtitle:
                                  "Block users you don't want to interact with",
                              onTap: _showBlockUsersScreen,
                            ),
                            _buildItem(
                              icon: Icons.flag_outlined,
                              title: 'Report a Problem',
                              subtitle:
                                  'Report suspicious or inappropriate behavior',
                              onTap: _showReportDialog,
                              isLast: true,
                            ),
                          ]),
                          _buildSectionTitle('Legal', Icons.gavel_rounded),
                          _buildBox([
                            _buildItem(
                              icon: Icons.policy_outlined,
                              title: 'Privacy Policy',
                              subtitle: 'Read our privacy policy',
                              onTap: () => Navigator.pushNamed(
                                context,
                                '/legal',
                                arguments: {
                                  'title': 'Privacy Policy',
                                  'content': '''Last updated: June 2025

1. Information We Collect
FactoryBridge collects information you provide when creating an account, including your name, email address, company name, and role (Brand or Factory). We also collect usage data to improve our services.

2. How We Use Your Information
We use your information to operate and improve the platform, facilitate connections between brands and factories, send service-related notifications, and ensure platform security.

3. Information Sharing
We do not sell your personal data. Your profile information is visible to other platform users according to your privacy settings. We may share data with trusted service providers who assist in operating our platform.

4. Data Security
All data is encrypted in transit and at rest. We use industry-standard security measures to protect your information from unauthorized access.

5. Your Rights
You have the right to access, update, or delete your personal data at any time through your account settings. You may also contact us to request data export or account deletion.

6. Contact Us
For privacy-related inquiries, please contact us at privacy@factorybridge.com.''',
                                },
                              ),
                            ),
                            _buildItem(
                              icon: Icons.description_outlined,
                              title: 'Terms & Conditions',
                              subtitle: 'Read our terms and conditions',
                              onTap: () => Navigator.pushNamed(
                                context,
                                '/legal',
                                arguments: {
                                  'title': 'Terms & Conditions',
                                  'content': '''Last updated: June 2025

1. Acceptance of Terms
By using FactoryBridge, you agree to these Terms & Conditions. If you do not agree, please discontinue use of the platform.

2. User Accounts
You are responsible for maintaining the confidentiality of your account credentials. You agree to provide accurate and up-to-date information during registration.

3. Platform Use
FactoryBridge is a B2B platform connecting fashion brands with manufacturers. Users may not misuse the platform for fraudulent activity, spam, or any illegal purpose.

4. Orders & Transactions
FactoryBridge facilitates connections between parties but is not responsible for the fulfillment of orders or disputes arising from transactions between brands and factories.

5. Intellectual Property
All content, logos, and materials on FactoryBridge are the property of FactoryBridge and may not be reproduced without permission.

6. Termination
We reserve the right to suspend or terminate accounts that violate these terms or engage in harmful behavior on the platform.

7. Limitation of Liability
FactoryBridge is not liable for any indirect or consequential damages arising from your use of the platform.

8. Contact Us
For legal inquiries, please contact us at legal@factorybridge.com.''',
                                },
                              ),
                              isLast: true,
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _navy,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: _beige),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: _beige,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBox(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFBF7F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x33E8D8C4), width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12081B36),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool isLast = false,
    bool isDanger = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDanger
                        ? const Color(0x14FF0000)
                        : const Color(0x18E8D8C4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDanger
                          ? const Color(0x22FF0000)
                          : const Color(0x44E8D8C4),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 19,
                    color: isDanger ? Colors.red : _navy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDanger ? Colors.red : _navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 12,
                          color: Color(0x99081B36),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (trailing != null)
                  trailing
                else if (onTap != null)
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: Color(0x44081B36),
                  ),
              ],
            ),
          ),
          if (!isLast)
            const Padding(
              padding: EdgeInsets.only(left: 66, right: 16),
              child: Divider(color: Color(0x1AE8D8C4), thickness: 1, height: 1),
            ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Crimson',
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE8D8C4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x66081B36), width: 1),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Crimson',
          fontSize: 12,
          color: _navy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
