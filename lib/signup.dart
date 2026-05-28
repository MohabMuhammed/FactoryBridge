import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'api/api_config.dart';
import 'user_profile_form.dart';
import 'selectusr.dart';
import 'widgets/focused_input_field.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class SignupScreen extends StatefulWidget {
  static const routeName = '/signup';
  final String? selectedUserType;

  const SignupScreen({super.key, this.selectedUserType});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  late TapGestureRecognizer _typeTapRecognizer;
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  Future<void> signupUser() async {
    final url = apiUri('auth/signup');

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "UserName": _usernameController.text.trim(), // Capital U
          "Email": _emailController.text.trim(), // Capital E
          "Password": _passwordController.text.trim(), // Capital P
          "ConfirmPassword": _confirmPasswordController.text
              .trim(), // Must be sent to the backend
          "Role": widget.selectedUserType, // Capital R
        }),
      );

      if (!mounted) return;
      Navigator.pop(context); // Hide the loading

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final loginUrl = apiUri('auth/login');
        final loginResponse = await http.post(
          loginUrl,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "Email": _emailController.text.trim(),
            "Password": _passwordController.text.trim(),
          }),
        );

        final loginData = jsonDecode(loginResponse.body);
        if (loginResponse.statusCode != 200 || loginData['token'] == null) {
          throw Exception(
            loginData['message'] ?? 'Signup succeeded, but login failed.',
          );
        }

        final token = loginData['token'].toString();
        final userRole =
            loginData['role']?.toString() ?? widget.selectedUserType ?? 'brand';

        UserProfileStore.instance.setAuthToken(token);
        UserProfileStore.instance.initialize(
          userType: userRole,
          username: _usernameController.text.trim(),
          email: _emailController.text.trim(),
        );

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Signup successful")));

        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            Navigator.pushReplacementNamed(
              context,
              UserProfileForm.routeName,
              arguments: userRole,
            );
          }
        });
      } else {
        // This will show the reason if there's still an issue (e.g., "Invalid role")
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Signup failed")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: Server connection failed")),
      );
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _typeTapRecognizer.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _typeTapRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.pushNamed(
          context,
          SelectUserScreen.routeName,
        );
      };
  }

  @override
  Widget build(BuildContext context) {
    final userTypeLabel = widget.selectedUserType == 'brand'
        ? 'Brand'
        : 'Factory';
    final String backgroundImage = widget.selectedUserType == 'factory'
        ? 'assets/SilksTopBackground.jpg'
        : 'assets/BagTopBackground.jpg';

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 220,
                  child: Image.asset(
                    backgroundImage,
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.topCenter,
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 220,
                  child: Container(color: Colors.black.withValues(alpha: 0.22)),
                ),
                Positioned(
                  top: 20,
                  left: 24,
                  right: 24,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FactoryBridge',
                        style: TextStyle(
                          color: AppColors.lightBackground,
                          fontSize: 32,
                          fontFamily: 'Lobster',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Bridging Factories to Fashion',
                        style: TextStyle(
                          color: AppColors.lightBackground,
                          fontSize: 16,
                          fontFamily: 'Lobster',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 150,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.lightBackground,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              'Sign up',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32,
                                fontFamily: 'Lobster',
                                fontWeight: FontWeight.w400,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 8),
                            RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Lobster',
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.primaryBlue,
                                ),
                                children: [
                                  const TextSpan(text: 'Signup as '),
                                  TextSpan(
                                    text: userTypeLabel,
                                    recognizer: _typeTapRecognizer,
                                    style: const TextStyle(
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  const TextSpan(text: ' to continue'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            _buildInputField(
                              'Username',
                              'Enter your Username',
                              controller: _usernameController,
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return 'Username is required';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              'Email',
                              'Enter your Email',
                              controller: _emailController,
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return 'Email is required';
                                if (!_isValidEmail(value))
                                  return 'Please enter a valid email';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              'Password',
                              'Enter your Password',
                              controller: _passwordController,
                              obscureText: !_showPassword,
                              showToggle: true,
                              isTextVisible: _showPassword,
                              onToggle: () => setState(
                                () => _showPassword = !_showPassword,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return 'Password is required';
                                if (value.length < 6)
                                  return 'At least 6 characters';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              'Confirm Password',
                              'Confirm your Password',
                              controller: _confirmPasswordController,
                              obscureText: !_showConfirmPassword,
                              showToggle: true,
                              isTextVisible: _showConfirmPassword,
                              onToggle: () => setState(
                                () => _showConfirmPassword =
                                    !_showConfirmPassword,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return 'Confirm your password';
                                if (value != _passwordController.text)
                                  return 'Passwords do not match';
                                return null;
                              },
                            ),
                            const SizedBox(height: 28),
                            SizedBox(
                              width: 150,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.buttonBlue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                ),
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    signupUser(); // call the updated function
                                  }
                                },
                                child: const Text(
                                  'Sign up',
                                  style: TextStyle(
                                    fontSize: 25,
                                    fontFamily: 'Lobster',
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Already have an account? ',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/login',
                                        arguments: widget.selectedUserType,
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.linkBlue,
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 0),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Login',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildInputField(
    String label,
    String hint, {
    bool obscureText = false,
    bool showToggle = false,
    bool isTextVisible = false,
    VoidCallback? onToggle,
    TextEditingController? controller,
    String? Function(String?)? validator,
  }) {
    return FocusedInputField(
      label: label,
      hint: hint,
      obscureText: obscureText,
      showToggle: showToggle,
      isTextVisible: isTextVisible,
      onToggle: onToggle,
      controller: controller,
      validator: validator,
    );
  }
}
