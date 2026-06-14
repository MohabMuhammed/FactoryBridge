import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'api/api_config.dart';
import 'api/user_profile_api.dart';
import 'selectusr.dart';
import 'brand_home.dart';
import 'factory_home.dart';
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
  static const _navy = Color(0xFF081B36);
  static const _beige = Color(0xFFE8D8C4);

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
          "Role": widget.userType,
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
          data['_id']?.toString() ??
              data['id']?.toString() ??
              data['userId']?.toString() ??
              data['user_id']?.toString(),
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
      backgroundColor: const Color(0xFFF0E8DE),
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
                    fit: BoxFit.cover,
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
                const Positioned(
                  top: 48,
                  left: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FactoryBridge',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontFamily: 'Lobster',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Bridging Factories to Brands',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontFamily: 'Lobster',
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
                      color: Color(0xFFF0E8DE),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: double.infinity,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Login',
                                          style: TextStyle(
                                            fontFamily: 'Crimson',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 24,
                                            color: _beige,
                                            height: 1.2,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        RichText(
                                          text: TextSpan(
                                            style: TextStyle(
                                              fontFamily: 'Crimson',
                                              fontSize: 13,
                                              color: _beige.withValues(
                                                alpha: 0.75,
                                              ),
                                            ),
                                            children: [
                                              const TextSpan(
                                                text: 'Signing in as ',
                                              ),
                                              if (widget.userType != null)
                                                TextSpan(
                                                  text:
                                                      widget.userType == 'brand'
                                                      ? 'Brand'
                                                      : 'Factory',
                                                  recognizer:
                                                      _typeTapRecognizer,
                                                  style: const TextStyle(
                                                    decoration: TextDecoration
                                                        .underline,
                                                    fontWeight: FontWeight.w700,
                                                    color: _beige,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: const BoxDecoration(
                                      color: Color(0x26E8D8C4),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.login_rounded,
                                      size: 28,
                                      color: _beige,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBF7F2),
                                borderRadius: BorderRadius.circular(20),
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
                                    icon: Icons.email_outlined,
                                    label: 'Email',
                                    hint: 'Enter your email',
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Email is required';
                                      }
                                      if (!_isValidEmail(value)) {
                                        return 'Enter a valid email';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  _buildField(
                                    icon: Icons.lock_outline,
                                    label: 'Password',
                                    hint: 'Enter your password',
                                    controller: _passwordController,
                                    obscureText: !_showPassword,
                                    showToggle: true,
                                    isVisible: _showPassword,
                                    onToggle: () => safeSetState(
                                      () => _showPassword = !_showPassword,
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Password is required';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/forgot-password',
                                  );
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.primaryBlue,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'Forgot password?',
                                  style: TextStyle(
                                    fontFamily: 'Crimson',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _navy,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  elevation: 3,
                                ),
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    loginUser();
                                  }
                                },
                                child: const Text(
                                  'Login',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'Crimson',
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Don\'t have an account? ',
                                  style: TextStyle(
                                    fontFamily: 'Crimson',
                                    fontSize: 14,
                                    color: Color(0x99081B36),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/signup',
                                      arguments: widget.userType,
                                    );
                                  },
                                  child: const Text(
                                    'Sign up',
                                    style: TextStyle(
                                      fontFamily: 'Crimson',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: _navy,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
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

  Widget _buildField({
    required IconData icon,
    required String label,
    required String hint,
    required TextEditingController controller,
    bool obscureText = false,
    bool showToggle = false,
    bool isVisible = false,
    VoidCallback? onToggle,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontFamily: 'Crimson', fontSize: 15, color: _navy),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(
          fontFamily: 'Crimson',
          fontSize: 14,
          color: Color(0x88081B36),
        ),
        hintStyle: const TextStyle(
          fontFamily: 'Crimson',
          fontSize: 13,
          color: Color(0x55081B36),
        ),
        prefixIcon: Icon(icon, size: 20, color: const Color(0x88081B36)),
        suffixIcon: showToggle
            ? IconButton(
                icon: Icon(
                  isVisible ? Icons.visibility_off : Icons.visibility,
                  size: 20,
                  color: const Color(0x88081B36),
                ),
                onPressed: onToggle,
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFF0E8DE),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0x33E8D8C4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0x44E8D8C4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _navy, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }
}
