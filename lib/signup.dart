import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'profile_data_store.dart';
import 'api/api_config.dart';
import 'user_profile_form.dart';
import 'selectusr.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'services/safe_state_mixin.dart';

class SignupScreen extends StatefulWidget {
  static const routeName = '/signup';
  final String? selectedUserType;

  const SignupScreen({super.key, this.selectedUserType});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with SafeStateMixin {
  static const _navy = Color(0xFF081B36);
  static const _beige = Color(0xFFE8D8C4);

  late TapGestureRecognizer _typeTapRecognizer;
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  bool _isValidEmail(String email) =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);

  Future<void> signupUser() async {
    final url = apiUri('auth/signup');
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "UserName": _usernameController.text.trim(),
          "Email": _emailController.text.trim(),
          "Password": _passwordController.text.trim(),
          "ConfirmPassword": _confirmPasswordController.text.trim(),
          "Role": widget.selectedUserType,
        }),
      );

      if (!mounted) return;
      Navigator.pop(context);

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
        UserProfileStore.instance.setUserId(
          loginData['_id']?.toString() ??
              loginData['id']?.toString() ??
              loginData['userId']?.toString() ??
              loginData['user_id']?.toString(),
        );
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
  void initState() {
    super.initState();
    _typeTapRecognizer = TapGestureRecognizer()
      ..onTap = () => Navigator.pushNamed(context, SelectUserScreen.routeName);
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
  Widget build(BuildContext context) {
    final userTypeLabel = widget.selectedUserType == 'brand'
        ? 'Brand'
        : 'Factory';
    final String backgroundImage = widget.selectedUserType == 'factory'
        ? 'assets/SilksTopBackground.jpg'
        : 'assets/BagTopBackground.jpg';

    return Scaffold(
      backgroundColor: const Color(0xFFF0E8DE),
      body: Stack(
        children: [
          // ── Background image ──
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

          // ── App name ──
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

          // ── Card ──
          Positioned(
            top: 150,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF0E8DE),
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // ── Header card ──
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Create Account',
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
                                        color: _beige.withValues(alpha: 0.75),
                                      ),
                                      children: [
                                        const TextSpan(text: 'Signing up as '),
                                        TextSpan(
                                          text: userTypeLabel,
                                          recognizer: _typeTapRecognizer,
                                          style: const TextStyle(
                                            decoration:
                                                TextDecoration.underline,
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
                                Icons.person_add_rounded,
                                size: 28,
                                color: _beige,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Fields card ──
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
                              icon: Icons.person_outline,
                              label: 'Username',
                              hint: 'Enter your username',
                              controller: _usernameController,
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Username is required'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            _buildField(
                              icon: Icons.email_outlined,
                              label: 'Email',
                              hint: 'Enter your email',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Email is required';
                                if (!_isValidEmail(v))
                                  return 'Enter a valid email';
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
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Password is required';
                                if (v.length < 6)
                                  return 'At least 6 characters';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _buildField(
                              icon: Icons.lock_outline,
                              label: 'Confirm Password',
                              hint: 'Confirm your password',
                              controller: _confirmPasswordController,
                              obscureText: !_showConfirmPassword,
                              showToggle: true,
                              isVisible: _showConfirmPassword,
                              onToggle: () => safeSetState(
                                () => _showConfirmPassword =
                                    !_showConfirmPassword,
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Confirm your password';
                                if (v != _passwordController.text)
                                  return 'Passwords do not match';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Sign up button ──
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _navy,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: 3,
                          ),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) signupUser();
                          },
                          child: const Text(
                            'Sign up',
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

                      // ── Login link ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(
                              fontFamily: 'Crimson',
                              fontSize: 14,
                              color: Color(0x99081B36),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(
                              context,
                              '/login',
                              arguments: widget.selectedUserType,
                            ),
                            child: const Text(
                              'Login',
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
