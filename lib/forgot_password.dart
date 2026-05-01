import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'constants/colors.dart';
import 'widgets/focused_input_field.dart';
import 'reset_password.dart';

class ForgotPasswordScreen extends StatefulWidget {
  static const routeName = '/forgot-password';

  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isLoading = false;
  String? _generatedOtp;

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // الربط مع الباك إند لإرسال الـ OTP
  Future<void> _sendOtp() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final url = Uri.parse(
          "http://192.168.1.14:3000/api/auth/forgot-password",
        );
        final response = await http.post(
          url,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"Email": _emailController.text.trim()}),
        );

        final data = jsonDecode(response.body);

        setState(() => _isLoading = false);

        if (response.statusCode == 200) {
          setState(() {
            _generatedOtp = data['otp'].toString();
          });
          _showOtpDialog();
        } else {
          _showSnackBar(data["message"] ?? "Error", Colors.red);
        }
      } catch (e) {
        setState(() => _isLoading = false);
        _showSnackBar("Connection error to server", Colors.red);
      }
    }
  }

  void _verifyOtp() {
    if (_otpController.text == _generatedOtp) {
      Navigator.of(context).pop(); // إغلاق الديالوج

      // تمرير الإيميل والـ OTP للشاشة التالية
      Navigator.pushNamed(
        context,
        ResetPasswordScreen.routeName,
        arguments: {
          'email': _emailController.text.trim(),
          'otp': _otpController.text.trim(),
        },
      );
    } else {
      _showSnackBar('Invalid OTP. Please try again.', Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _showOtpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Enter OTP',
            style: TextStyle(
              fontFamily: 'Lobster',
              color: AppColors.primaryBlue,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'We\'ve sent a 6-digit OTP to your email.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: 'OTP',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _verifyOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonBlue,
              ),
              child: const Text(
                'Verify',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Reset Password',
          style: TextStyle(fontFamily: 'Lobster', color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Icon(
                Icons.lock_reset,
                size: 80,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(height: 24),
              const Text(
                'Forgot Password?',
                style: TextStyle(
                  fontSize: 28,
                  fontFamily: 'Lobster',
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 40),
              FocusedInputField(
                label: 'Email',
                hint: 'Enter your email address',
                controller: _emailController,
                validator: (value) => (value == null || !_isValidEmail(value))
                    ? 'Enter a valid email'
                    : null,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _sendOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Send OTP',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontFamily: 'Lobster',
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
