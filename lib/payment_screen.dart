import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'services/safe_state_mixin.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api/api_config.dart';


class PaymentScreen extends StatefulWidget {
  static const routeName = '/payment';
  final Map<String, dynamic> contract;
  final bool isRemaining; // ← أضيفي دي

  const PaymentScreen({super.key, required this.contract, this.isRemaining = false});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen>
    with SafeStateMixin, SingleTickerProviderStateMixin {
  String _selectedMethod = 'card'; // 'card' or 'bank'
  bool _isSubmitting = false;
  bool _isDone = false;
  late AnimationController _doneController;
  late Animation<double> _doneScale;

  // Card fields
  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _promoCodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Promo code state
  String? _appliedPromo;
  double _discountAmount = 0;
  bool _isValidatingPromo = false;

  @override
  void initState() {
    super.initState();
    _doneController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _doneScale = CurvedAnimation(
      parent: _doneController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _doneController.dispose();
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _promoCodeController.dispose();
    super.dispose();
  }

  // ── Extract contract data ────────────────────────────────────────────────
  Map<String, dynamic> get _order =>
      widget.contract['order'] as Map<String, dynamic>? ?? {};

  double get _totalPrice => (_order['totalPrice'] as num?)?.toDouble() ?? 0;
  double get _deposit => (_order['deposit'] as num?)?.toDouble() ?? _totalPrice * 0.3;
  double get _remaining => _totalPrice - _deposit;
  
  // Apply discount to the relevant amount
  double get _depositAfterDiscount => (_deposit - _discountAmount).clamp(0, double.infinity);
  double get _remainingAfterDiscount => (_remaining - _discountAmount).clamp(0, double.infinity);
  double get _amountToPay => widget.isRemaining ? _remainingAfterDiscount : _depositAfterDiscount;

  String get _productName => _order['productName'] ?? '-';

  String get _currency => _order['currency'] ?? 'EGP';
  // ── Validate and Apply Promo Code ──────────────────────────────────
  Future<void> _validateAndApplyPromo() async {
    final code = _promoCodeController.text.trim();
    if (code.isEmpty) return;

    safeSetState(() => _isValidatingPromo = true);

    try {
      final token = UserProfileStore.instance.authToken ?? '';
      final orderId = _order['_id']?.toString() ?? '';

      final response = await http.post(
        apiUri('orders/$orderId/apply-promo'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'promoCode': code}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final discount = (data['discountAmount'] as num?)?.toDouble() ?? 0;

        safeSetState(() {
          _appliedPromo = code;
          _discountAmount = discount;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Promo code applied! Discount: $_currency ${discount.toStringAsFixed(0)}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid promo code'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error validating promo code: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      safeSetState(() => _isValidatingPromo = false);
    }
  }
  // ── Submit Payment ───────────────────────────────────────────────────────
  Future<void> _submitPayment() async {
    if (_selectedMethod == 'card' && !_formKey.currentState!.validate()) return;

    safeSetState(() => _isSubmitting = true);

    try {
      final token = UserProfileStore.instance.authToken ?? '';



final orderId = _order['_id']?.toString() ?? '';
final endpoint = widget.isRemaining ? 'orders/$orderId/pay-remaining' : 'orders/$orderId/pay-deposit';
final response = await http.put(
  apiUri(endpoint),
  headers: {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  },
  body: jsonEncode({
    'method': _selectedMethod,
    'promoCode': _appliedPromo,
    'discountAmount': _discountAmount,
  }),
);
if (response.statusCode != 200) throw Exception('Payment failed');

      // final response = await http.post(
      //   apiUri('payments/pay'),
      //   headers: {
      //     'Content-Type': 'application/json',
      //     'Authorization': 'Bearer $token',
      //   },
      //   body: jsonEncode(body),
      // );

      safeSetState(() {
        _isSubmitting = false;
        _isDone = true;
      });
      _doneController.forward();
    } catch (e) {
      safeSetState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isDone) return _buildSuccessScreen();

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        title: const Text(
          'Payment',
          style: TextStyle(fontFamily: 'Crimson', fontSize: 22),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Order Summary ──────────────────────────────────────────────
              _buildSummaryCard(),
              const SizedBox(height: 20),

              // ── Promo Code ────────────────────────────────────────────────
              _buildPromoCodeSection(),
              const SizedBox(height: 20),

              // ── Payment Method ─────────────────────────────────────────────
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 12),
              _buildMethodSelector(),
              const SizedBox(height: 20),

              // ── Card Details ───────────────────────────────────────────────
              if (_selectedMethod == 'card') ...[
                _buildCardVisual(),
                const SizedBox(height: 16),
                _buildCardForm(),
                const SizedBox(height: 20),
              ],

              // ── Bank Transfer Info ─────────────────────────────────────────
              if (_selectedMethod == 'bank') ...[
                _buildBankInfo(),
                const SizedBox(height: 20),
              ],

              // ── Pay Button ─────────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    disabledBackgroundColor: AppColors.primaryBlue.withAlpha(
                      120,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : Text(
                       'Pay ${widget.isRemaining ? 'Remaining' : 'Deposit'} $_currency ${_amountToPay.toStringAsFixed(0)}',


                          style: const TextStyle(
                            fontSize: 18,
                            fontFamily: 'Crimson',
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Your payment is secured and encrypted 🔒',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                    fontFamily: 'Crimson',
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Order Summary Card ───────────────────────────────────────────────────
  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long, color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Order Summary',
                style: TextStyle(
                  color: Colors.white70,
                  fontFamily: 'Crimson',
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _productName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontFamily: 'Crimson',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _summaryRow(
            'Total Price',
            '$_currency ${_totalPrice.toStringAsFixed(0)}',
            isTotal: false,
          ),
          const SizedBox(height: 8),
          const Divider(color: Colors.white24),
          const SizedBox(height: 8),
          _summaryRow(
            'Deposit Due (30%)',
            '$_currency ${_deposit.toStringAsFixed(0)}',
            isTotal: false,
          ),
          if (_discountAmount > 0) ...[const SizedBox(height: 8),
          _summaryRow(
            'Discount',
            '-$_currency ${_discountAmount.toStringAsFixed(0)}',
            isTotal: false,
            muted: false,
            isDiscount: true,
          ),],
          const SizedBox(height: 8),
          const Divider(color: Colors.white24),
          const SizedBox(height: 8),
          _summaryRow(
            'Amount to Pay',
            '$_currency ${_amountToPay.toStringAsFixed(0)}',
            isTotal: true,
          ),
          const SizedBox(height: 4),
          _summaryRow(
            'Remaining After',
            '$_currency ${_remainingAfterDiscount.toStringAsFixed(0)}',
            isTotal: false,
            muted: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool isTotal = false,
    bool muted = false,
    bool isDiscount = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: muted ? Colors.white38 : isDiscount ? Colors.green[100] : Colors.white70,
            fontFamily: 'Crimson',
            fontSize: isTotal ? 16 : 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: muted ? Colors.white38 : isDiscount ? Colors.green[100] : Colors.white,
            fontFamily: 'Crimson',
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.normal,
            fontSize: isTotal ? 20 : 13,
          ),
        ),
      ],
    );
  }
  // ── Promo Code Section ────────────────────────────────────────────
  Widget _buildPromoCodeSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _appliedPromo != null ? Colors.green : AppColors.borderGray),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_offer, color: AppColors.primaryBlue, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Have a Promo Code?',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
              const Spacer(),
              if (_appliedPromo != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        _appliedPromo!.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promoCodeController,
                  enabled: _appliedPromo == null,
                  decoration: InputDecoration(
                    hintText: 'Enter code',
                    prefixIcon: const Icon(Icons.card_giftcard, color: AppColors.primaryBlue, size: 18),
                    suffixIcon: _appliedPromo != null
                        ? GestureDetector(
                            onTap: () {
                              safeSetState(() {
                                _promoCodeController.clear();
                                _appliedPromo = null;
                                _discountAmount = 0;
                              });
                            },
                            child: const Icon(Icons.close, color: Colors.red, size: 18),
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.lightBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.primaryBlue,
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  style: const TextStyle(
                    fontFamily: 'Crimson',
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _appliedPromo != null || _isValidatingPromo ? null : _validateAndApplyPromo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  disabledBackgroundColor: AppColors.primaryBlue.withAlpha(120),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isValidatingPromo
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Apply',
                        style: TextStyle(
                          fontFamily: 'Crimson',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // ── Method Selector ──────────────────────────────────────────────────────
  Widget _buildMethodSelector() {
    return Row(
      children: [
        Expanded(
          child: _methodOption(
            'card',
            Icons.credit_card,
            'Credit / Debit Card',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _methodOption('bank', Icons.account_balance, 'Bank Transfer'),
        ),
      ],
    );
  }

  Widget _methodOption(String value, IconData icon, String label) {
    final isSelected = _selectedMethod == value;
    return GestureDetector(
      onTap: () => safeSetState(() => _selectedMethod = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : AppColors.borderGray,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryBlue.withAlpha(40),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.primaryBlue,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Card Visual ──────────────────────────────────────────────────────────
  Widget _buildCardVisual() {
    return Container(
      width: double.infinity,
      height: 180,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A237E), Color(0xFF1565C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withAlpha(80),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'CARD',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  letterSpacing: 2,
                  fontFamily: 'Crimson',
                ),
              ),
              Container(
                width: 40,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.contactless,
                  color: Colors.white70,
                  size: 20,
                ),
              ),
            ],
          ),
          const Spacer(),
          ValueListenableBuilder(
            valueListenable: _cardNumberController,
            builder: (context, value, child) {
              final raw = _cardNumberController.text.replaceAll(' ', '');
              final display = raw.isEmpty
                  ? '**** **** **** ****'
                  : raw
                        .padRight(16, '*')
                        .replaceAllMapped(
                          RegExp(r'.{4}'),
                          (m) => '${m.group(0)} ',
                        )
                        .trim();
              return Text(
                display,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  letterSpacing: 3,
                  fontFamily: 'Crimson',
                  fontWeight: FontWeight.w700,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ValueListenableBuilder(
                valueListenable: _cardNameController,
                builder: (context, value, child) => Text(
                  _cardNameController.text.isEmpty
                      ? 'CARD HOLDER'
                      : _cardNameController.text.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontFamily: 'Crimson',
                  ),
                ),
              ),
              ValueListenableBuilder(
                valueListenable: _expiryController,
                builder: (context, value, child) => Text(
                  _expiryController.text.isEmpty
                      ? 'MM/YY'
                      : _expiryController.text,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontFamily: 'Crimson',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Card Form ────────────────────────────────────────────────────────────
  Widget _buildCardForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _cardField(
            controller: _cardNameController,
            label: 'Cardholder Name',
            hint: 'Name on card',
            icon: Icons.person_outline,
            inputType: TextInputType.name,
          ),
          const SizedBox(height: 12),
          _cardField(
            controller: _cardNumberController,
            label: 'Card Number',
            hint: '0000 0000 0000 0000',
            icon: Icons.credit_card,
            inputType: TextInputType.number,
            formatter: _CardNumberFormatter(),
            maxLength: 19,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _cardField(
                  controller: _expiryController,
                  label: 'Expiry',
                  hint: 'MM/YY',
                  icon: Icons.date_range_outlined,
                  inputType: TextInputType.number,
                  formatter: _ExpiryFormatter(),
                  maxLength: 5,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _cardField(
                  controller: _cvvController,
                  label: 'CVV',
                  hint: '***',
                  icon: Icons.lock_outline,
                  inputType: TextInputType.number,
                  maxLength: 4,
                  obscure: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cardField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType inputType = TextInputType.text,
    TextInputFormatter? formatter,
    int? maxLength,
    bool obscure = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: inputType,
      obscureText: obscure,
      maxLength: maxLength,
      inputFormatters: formatter != null ? [formatter] : null,
      validator: (v) {
        if (v == null || v.isEmpty) return '$label is required';
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
        prefixIcon: Icon(icon, color: AppColors.primaryBlue, size: 20),
        labelStyle: const TextStyle(
          color: AppColors.primaryBlue,
          fontFamily: 'Crimson',
        ),
        filled: true,
        fillColor: AppColors.lightBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.errorRed),
        ),
      ),
    );
  }

  // ── Bank Transfer Info ───────────────────────────────────────────────────
  Widget _buildBankInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance,
                color: AppColors.primaryBlue,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Bank Transfer Details',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _bankRow('Bank Name', 'CIB Bank'),
          _bankRow('Account Name', 'FactoryBridge Co.'),
          _bankRow('Account Number', '1234567890'),
          _bankRow('IBAN', 'EG380019000500000000263180002'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.amber, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'After transfer, send the receipt to support and your order will be confirmed within 24 hours.',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bankRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontFamily: 'Crimson',
              fontSize: 13,
            ),
          ),
          Row(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Crimson',
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$label copied!'),
                      duration: const Duration(seconds: 1),
                      backgroundColor: AppColors.primaryBlue,
                    ),
                  );
                },
                child: const Icon(
                  Icons.copy,
                  size: 14,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Success Screen ───────────────────────────────────────────────────────
  Widget _buildSuccessScreen() {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _doneScale,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.green.withAlpha(20),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.green, width: 3),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.green,
                    size: 64,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Payment Successful!',
                style: TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 12),
              Text(
'Your ${widget.isRemaining ? 'remaining payment' : 'deposit'} of $_currency ${_amountToPay.toStringAsFixed(0)} has been received.\n${widget.isRemaining ? 'Order will be marked as complete.' : 'The factory will start production soon.'}',                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Crimson',
                  fontSize: 15,
                  color: AppColors.secondaryText,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Back to Home',
                    style: TextStyle(
                      fontFamily: 'Crimson',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Formatters ───────────────────────────────────────────────────────────────
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(text[i]);
    }
    final string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll('/', '');
    if (text.length >= 2) {
      final formatted = '${text.substring(0, 2)}/${text.substring(2)}';
      return newValue.copyWith(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    return newValue;
  }
}