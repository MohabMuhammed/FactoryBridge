import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'profile_data_store.dart';
import 'api/api_service.dart';  // ← CHANGE: Use api_service instead of api_config
import 'user_profile_form.dart';
import 'widgets/focused_input_field.dart';

class SignupScreen extends StatefulWidget {
  static const routeName = '/signup';
  final String? selectedUserType;

  const SignupScreen({super.key, this.selectedUserType});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _isLoading = false;  // ← ADD: Loading state

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // ← REPLACE: Use ApiService instead of direct http calls
  Future<void> signupUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Use ApiService.register() instead of separate signup/login calls
      final response = await ApiService.register({
        'userType': widget.selectedUserType ?? 'brand',  // 'brand' or 'factory'
        'name': _usernameController.text.trim(),        // Maps to 'name' in backend
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
        'companyName': _usernameController.text.trim(),  // Use username as company name initially
        'contactNumber': '',  // Optional - can be updated later in profile
        'location': {
          'city': '',
          'country': '',
        },
      });
      
      if (!mounted) return;

      // Extract user data from response
      final token = response['token'];
      final userRole = response['user']['userType'];
      final email = response['user']['email'];
      final userName = response['user']['name'];

      // Store user profile
      UserProfileStore.instance.setAuthToken(token);
      UserProfileStore.instance.initialize(
        userType: userRole,
        username: userName,
        email: email,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Signup successful! Please complete your profile."),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate to profile completion form
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          Navigator.pushReplacementNamed(
            context,
            UserProfileForm.routeName,
            arguments: userRole,
          );
        }
      });
      
    } catch (e) {
      if (!mounted) return;
      
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      
      // Clean up common error messages
      if (errorMessage.contains('E11000') || errorMessage.contains('duplicate')) {
        errorMessage = 'Email already exists. Please use a different email or login.';
      }
      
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

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
                            Text(
                              'Signup as $userTypeLabel to continue',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: 'Lobster',
                                fontWeight: FontWeight.w400,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _buildInputField(
                              'Full Name',
                              'Enter your full name',
                              controller: _usernameController,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Full name is required';
                                }
                                if (value.length < 2) {
                                  return 'Name must be at least 2 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              'Email',
                              'Enter your Email',
                              controller: _emailController,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Email is required';
                                }
                                if (!_isValidEmail(value)) {
                                  return 'Please enter a valid email';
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
                              onToggle: () => setState(
                                () => _showPassword = !_showPassword,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Password is required';
                                }
                                if (value.length < 6) {
                                  return 'At least 6 characters';
                                }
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
                                if (value == null || value.isEmpty) {
                                  return 'Confirm your password';
                                }
                                if (value != _passwordController.text) {
                                  return 'Passwords do not match';
                                }
                                return null;
                              },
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
                                    signupUser();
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
