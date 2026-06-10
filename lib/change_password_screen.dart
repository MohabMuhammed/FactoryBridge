import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'services/safe_state_mixin.dart';

class ChangePasswordScreen extends StatefulWidget {
  static const routeName = '/change-password';
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen>
    with SafeStateMixin {
  static const _navy = Color(0xFF081B36);
  static const _beige = Color(0xFFE8D8C4);

  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confPassCtrl = TextEditingController();

  bool _oldVisible = false;
  bool _newVisible = false;
  bool _confVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    final old = _oldPassCtrl.text.trim();
    final newP = _newPassCtrl.text.trim();
    final conf = _confPassCtrl.text.trim();

    if (old.isEmpty || newP.isEmpty || conf.isEmpty) {
      _showSnack('Please fill all fields');
      return;
    }
    if (newP != conf) {
      _showSnack('New passwords do not match');
      return;
    }
    if (newP.length < 6) {
      _showSnack('Password must be at least 6 characters');
      return;
    }

    safeSetState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      print('TOKEN: $token');

      final res = await http.put(
        Uri.parse(
          'https://factorybridge-backend-production-5b48.up.railway.app/api/auth/change-password',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'oldPassword': old, 'newPassword': newP}),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        _showSnack('Password changed successfully ✓');
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.pop(context);
      } else {
        _showSnack(data['message'] ?? 'Something went wrong');
      }
    } catch (e) {
      _showSnack('Connection error');
    }

    safeSetState(() => _isLoading = false);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Crimson')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0E8DE),
      body: SafeArea(
        child: Column(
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
                          'Change\nPassword',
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
                          'Update your password regularly\nto keep your account safe.',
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
                      Icons.lock_reset_rounded,
                      size: 36,
                      color: _beige,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBF7F2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0x33E8D8C4),
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12081B36),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildField(
                        controller: _oldPassCtrl,
                        label: 'Current Password',
                        visible: _oldVisible,
                        onToggle: () =>
                            setState(() => _oldVisible = !_oldVisible),
                      ),
                      const SizedBox(height: 16),
                      _buildField(
                        controller: _newPassCtrl,
                        label: 'New Password',
                        visible: _newVisible,
                        onToggle: () =>
                            setState(() => _newVisible = !_newVisible),
                      ),
                      const SizedBox(height: 16),
                      _buildField(
                        controller: _confPassCtrl,
                        label: 'Confirm New Password',
                        visible: _confVisible,
                        onToggle: () =>
                            setState(() => _confVisible = !_confVisible),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _navy,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isLoading ? null : _changePassword,
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: _beige,
                                  strokeWidth: 2,
                                )
                              : const Text(
                                  'Update Password',
                                  style: TextStyle(
                                    fontFamily: 'Crimson',
                                    fontSize: 16,
                                    color: _beige,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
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
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required bool visible,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: !visible,
      style: const TextStyle(
        fontFamily: 'Crimson',
        fontSize: 15,
        color: Color(0xFF081B36),
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Crimson',
          color: Color(0x99081B36),
        ),
        filled: true,
        fillColor: const Color(0xFFF0E8DE),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0x33E8D8C4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0x44E8D8C4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF081B36), width: 1.5),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: const Color(0x99081B36),
            size: 20,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }
}
