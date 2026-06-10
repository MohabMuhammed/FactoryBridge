import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'constants/colors.dart';
import 'widgets/focused_input_field.dart';
import 'api/api_config.dart';
import 'login.dart';
import 'services/safe_state_mixin.dart';

class ResetPasswordScreen extends StatefulWidget {
  static const routeName = '/reset-password';

  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> with SafeStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword(String email, String otp) async {
    if (_formKey.currentState!.validate()) {
      safeSetState(() => _isLoading = true);

      try {
        final url = apiUri('auth/reset-password');
        final response = await http.post(
          url,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "Email": email,
            "OTP": otp,
            "NewPassword": _newPasswordController.text,
            "ConfirmPassword": _confirmPasswordController.text,
          }),
        );

        final data = jsonDecode(response.body);
        safeSetState(() => _isLoading = false);

        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password reset successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            LoginScreen.routeName,
            (route) => false,
          );
        } else {
          _showErrorSnackBar(data["message"] ?? "Reset failed");
        }
      } catch (e) {
        safeSetState(() => _isLoading = false);
        _showErrorSnackBar("Connection error");
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Receive data sent from the ForgotPassword screen
    final Map<String, dynamic> args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    final String email = args['email'] ?? "";
    final String otp = args['otp'] ?? "";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        title: const Text(
          'Reset Password',
          style: TextStyle(fontFamily: 'Lobster', color: Colors.white),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Icon(
                Icons.lock_outline,
                size: 80,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(height: 24),
              const Text(
                'Create New Password',
                style: TextStyle(
                  fontSize: 28,
                  fontFamily: 'Lobster',
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Resetting for: $email',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 40),

              // Edit: add the missing hint
              FocusedInputField(
                label: 'New Password',
                hint:
                    'Enter your new password', // the parameter that caused the error
                controller: _newPasswordController,
                obscureText: !_showNewPassword,
                showToggle: true,
                isTextVisible: _showNewPassword,
                onToggle: () =>
                    safeSetState(() => _showNewPassword = !_showNewPassword),
                validator: (value) => (value == null || value.length < 6)
                    ? 'Password must be at least 6 characters'
                    : null,
              ),

              const SizedBox(height: 16),

              // Edit: add the missing hint
              FocusedInputField(
                label: 'Confirm New Password',
                hint:
                    'Re-type your password', // the parameter that caused the error
                controller: _confirmPasswordController,
                obscureText: !_showConfirmPassword,
                showToggle: true,
                isTextVisible: _showConfirmPassword,
                onToggle: () => safeSetState(
                  () => _showConfirmPassword = !_showConfirmPassword,
                ),
                validator: (value) => (value != _newPasswordController.text)
                    ? 'Passwords do not match'
                    : null,
              ),

              const SizedBox(height: 32),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () => _resetPassword(email, otp),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Reset Password',
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Lobster',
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