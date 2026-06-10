import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'api/api_config.dart';
import 'api/user_profile_api.dart';
import 'selectusr.dart';
import 'brand_home.dart';
import 'factory_home.dart';
import 'widgets/focused_input_field.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'admin_dashboard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/safe_state_mixin.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';
  final String? userType;

  const LoginScreen({super.key, this.userType});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SafeStateMixin {
  late TapGestureRecognizer _typeTapRecognizer;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;

  Future<void> loginUser() async {
    final url = apiUri('auth/login');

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
          "Email": _emailController.text.trim(),
          "Password": _passwordController.text.trim(),
        }),
      );

      if (!mounted) return;
      Navigator.pop(context);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print('login response: ${response.body}');
        final token = data['token']?.toString();
        final userRole = data['role']?.toString() ?? 'brand';
        final email =
            data['Email'] ?? data['email'] ?? _emailController.text.trim();
        final username =
            data['UserName'] ??
            data['userName'] ??
            data['username'] ??
            _emailController.text.trim();

        if (token == null || token.isEmpty) {
          throw Exception('Missing authentication token from backend');
        }

        UserProfileStore.instance.setAuthToken(token);
        UserProfileStore.instance.setUserId(
          data['_id']?.toString() ?? data['id']?.toString(),
        );

        try {
          final backendProfile = await UserProfileApi.fetchProfile(
            userRole,
            token,
          );
          if (backendProfile != null) {
            backendProfile.email = email;
            backendProfile.username = username;
            UserProfileStore.instance.current = backendProfile;
          } else {
            UserProfileStore.instance.initialize(
              userType: userRole,
              username: username,
              email: email,
            );
          }
        } catch (profileError) {
          print('Error fetching profile: $profileError');
          // Initialize with basic data if profile fetch fails
          UserProfileStore.instance.initialize(
            userType: userRole,
            username: username,
            email: email,
          );
        }

        // ✅ Save the session so the user won't need to log in next time
        await UserProfileStore.instance.saveSession();
        final prefs = await SharedPreferences.getInstance();
await prefs.setString('token', token);

        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Login successful!')));
        final targetRoute = userRole == 'factory'
            ? FactoryHomeScreen.routeName
            : userRole == 'brand'
            ? BrandHomeScreen.routeName
            : userRole == 'admin'
            ? AdminDashboardScreen.routeName
            : SelectUserScreen.routeName;
        Navigator.pushNamedAndRemoveUntil(
          context,
          targetRoute,
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Login failed")),
        );
      }
    } catch (e) {
      print('Login error: $e');
      if (!mounted) return;
      try {
        Navigator.pop(context);
      } catch (_) {}
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _typeTapRecognizer.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _typeTapRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.pushNamed(context, SelectUserScreen.routeName);
      };
  }

  @override
  Widget build(BuildContext context) {
    final String backgroundImage = widget.userType == 'factory'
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
                              'Login',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32,
                                fontFamily: 'Lobster',
                                fontWeight: FontWeight.w400,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (widget.userType != null)
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Lobster',
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.primaryBlue,
                                  ),
                                  children: [
                                    const TextSpan(text: 'Login as '),
                                    TextSpan(
                                      text: widget.userType == 'brand'
                                          ? 'Brand'
                                          : 'Factory',
                                      recognizer: _typeTapRecognizer,
                                      style: const TextStyle(
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 20),
                            _buildInputField(
                              'Email',
                              'Enter your Email',
                              controller: _emailController,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Email is required';
                                }
                                if (!_isValidEmail(value)) {
                                  return 'Please enter a valid email address';
                                }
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
                              onToggle: () {
                                safeSetState(() {
                                  _showPassword = !_showPassword;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Password is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 12.0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Forgot password? ',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/forgot-password',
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
                                        'Click here',
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
                                    loginUser();
                                  }
                                },
                                child: const Text(
                                  'Login',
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
                                    'Don\'t have an account? ',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/signup',
                                        arguments: widget.userType,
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
                                      'Sign up',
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