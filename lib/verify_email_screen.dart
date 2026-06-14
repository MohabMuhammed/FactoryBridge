import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api/api_config.dart';
import 'profile_data_store.dart';
import 'api/user_profile_api.dart';
import 'user_profile_form.dart';

class VerifyEmailScreen extends StatefulWidget {
  static const routeName = '/verify-email';
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const _navy = Color(0xFF081B36);
  static const _beige = Color(0xFFE8D8C4);

  final _otpController = TextEditingController();
  bool _loading = false;
  late Map<String, dynamic> _args;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter the 6-digit code")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // 1) verify OTP
      final verifyRes = await http.post(
        apiUri('auth/verify-email'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"Email": _args['email'], "OTP": otp}),
      );

      final verifyData = jsonDecode(verifyRes.body);
      if (verifyRes.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(verifyData['message'] ?? "Invalid OTP")),
        );
        setState(() => _loading = false);
        return;
      }

      // 2) login تلقائي
      final loginRes = await http.post(
        apiUri('auth/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "Email": _args['email'],
          "Password": _args['password'],
        }),
      );

      final loginData = jsonDecode(loginRes.body);
      if (loginRes.statusCode != 200 || loginData['token'] == null) {
        throw Exception(loginData['message'] ?? 'Login failed after verify');
      }

      final token = loginData['token'].toString();
      final userRole = loginData['role']?.toString() ?? _args['role'] ?? 'brand';

      UserProfileStore.instance.setAuthToken(token);
      UserProfileStore.instance.setUserId(loginData['_id']?.toString());

      try {
        final profile = await UserProfileApi.fetchProfile(userRole, token);
        if (profile != null) {
          profile.email = _args['email'];
          UserProfileStore.instance.current = profile;
        } else {
          UserProfileStore.instance.initialize(
            userType: userRole,
            username: _args['email'],
            email: _args['email'],
          );
        }
      } catch (_) {
        UserProfileStore.instance.initialize(
          userType: userRole,
          username: _args['email'],
          email: _args['email'],
        );
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        UserProfileForm.routeName,
        arguments: userRole,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }

    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0E8DE),
      appBar: AppBar(
        backgroundColor: _navy,
        iconTheme: const IconThemeData(color: _beige),
        title: const Text(
          'Verify Email',
          style: TextStyle(fontFamily: 'Crimson', color: _beige, fontSize: 20),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            const Text(
              'Enter verification code',
              style: TextStyle(
                fontFamily: 'Crimson',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We sent a 6-digit code to ${_args['email'] ?? ''}',
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 15,
                color: Color(0x99081B36),
              ),
            ),
            const SizedBox(height: 32),
            TextFormField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Crimson',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: _navy,
                letterSpacing: 12,
              ),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: const Color(0xFFFBF7F2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0x44E8D8C4)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _navy, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _loading ? null : _verifyOtp,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Verify',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Crimson',
                          fontWeight: FontWeight.w700,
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
}