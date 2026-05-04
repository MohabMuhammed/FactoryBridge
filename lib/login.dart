import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'api/api_service.dart';  // ← CHANGE: Use api_service instead of api_config
import 'selectusr.dart';
import 'brand_home.dart';
import 'factory_home.dart';
import 'widgets/focused_input_field.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';
  final String? userType;

  const LoginScreen({super.key, this.userType});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;
  bool _isLoading = false;  // ← ADD: Loading state

  // ← REPLACE: Use ApiService instead of direct http call
  Future<void> loginUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Use ApiService.login() instead of direct http.post
      final response = await ApiService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      if (!mounted) return;

      // Extract user data from response (adjust keys based on your backend)
      final token = response['token'];
      final userRole = response['user']['userType']; // 'factory' or 'brand'
      final email = response['user']['email'] ?? _emailController.text.trim();
      final userName = response['user']['name'] ?? '';
      //final companyName = response['user']['companyName'] ?? '';

      // Store user profile
      UserProfileStore.instance.setAuthToken(token);
      
      // Create profile object (adjust based on your UserProfileStore structure)
      UserProfileStore.instance.initialize(
        userType: userRole,
        username: userName,
        email: email,
      );

      // Optional: Store additional data
      // UserProfileStore.instance.current?.companyName = companyName;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login successful!'), backgroundColor: Colors.green),
      );

      // Navigate based on user type
      final targetRoute = userRole == 'factory'
          ? FactoryHomeScreen.routeName
          : userRole == 'brand'
          ? BrandHomeScreen.routeName
          : SelectUserScreen.routeName;

      Navigator.pushNamedAndRemoveUntil(
        context,
        targetRoute,
        (route) => false,
      );
      
    } catch (e) {
      if (!mounted) return;
      
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
                          color: AppColors.lightBlue,
                          fontSize: 32,
                          fontFamily: 'Lobster',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Bridging Factories to Fashion',
                        style: TextStyle(
                          color: AppColors.softCream,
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
                            const SizedBox(height: 28),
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
                                setState(() {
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
                            // ← UPDATE: Show loading indicator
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
                                onPressed: _isLoading ? null : () {
                                  if (_formKey.currentState!.validate()) {
                                    loginUser();
                                  }
                                },
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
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